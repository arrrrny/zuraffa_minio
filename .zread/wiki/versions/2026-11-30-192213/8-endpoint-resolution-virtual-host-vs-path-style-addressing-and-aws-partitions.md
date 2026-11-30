Every S3 request the client sends resolves to a concrete URL through a single, deterministic function: `MinioClient.getRequestUrl`. That function is where three concerns meet — **which host** to talk to (endpoint resolution), **how the bucket is placed in the URL** (virtual-host vs. path-style), and **which AWS partition and region the host belongs to**. This page dissects that resolution path, explains why the fork deliberately diverges from upstream on two of these axes, and shows how the resolved host is kept in lock-step with the SigV4 signature so the two can never disagree. The scope is strictly the address/endpoint layer; the signing math itself lives in [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction), and the retry/caching machinery that feeds region into this layer is covered in [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery).

Sources: [minio_client.dart](lib/src/minio_client.dart#L310-L384)

## The Endpoint Resolution Pipeline
Endpoint resolution is not scattered across the codebase; it is concentrated in `getRequestUrl`, which every request — real, presigned, or `objectUrl` — funnels through. The function accepts optional `host`, `port`, and `useSSL` overrides, computes an **effective region**, decides path-style vs. virtual-host, and only then assembles the `Uri`. The critical design invariant is stated in the code's own comments: *the effective region is the one the signature will claim, and it decides the AWS host as well, so host and signature can never disagree.* This coupling is the backbone of the whole page.

```mermaid
flowchart TD
    A["getRequestUrl(bucket, object, region, host, port, useSSL)"] --> B["effectiveSSL = useSSL ?? minio.useSSL"]
    B --> C["hasHostOverride = host != null"]
    C --> D["hostName = (host ?? endPoint).toLowerCase()"]
    D --> E["effectiveRegion = region ?? minio.region ?? 'us-east-1'"]
    E --> F{"isAmazonEndpoint(hostName)?"}
    F -- "No" --> J["pathStyle = minio.pathStyle ?? true"]
    F -- "Yes" --> G{"!hasHostOverride AND isGlobalAmazonEndpoint?"}
    G -- "Yes" --> H["hostName = getS3Endpoint(effectiveRegion)"]
    G -- "No" --> I["keep hostName as-is"]
    H --> J
    I --> J
    J --> K{"pathStyle?"}
    K -- "true (default)" --> L["path = /bucket[/object]"]
    K -- "false" --> M["hostName = bucket.hostName; path = /object"]
    L --> N["return Uri(scheme, host, port, path, query)"]
    M --> N
```

Two defaults anchor the whole flow. First, `pathStyle` defaults to `true` — the upstream behavior — so an Amazon endpoint without an explicit setting still produces `https://s3-<region>.amazonaws.com/<bucket>/<key>`. Second, when no region is supplied anywhere, the code falls back to `us-east-1` rather than dereferencing a nullable field, which is the fix for upstream issue #43 where `minio.region!` threw "Unexpected null value" for any Amazon endpoint used without an explicit region.

Sources: [minio_client.dart](lib/src/minio_client.dart#L325-L366), [minio_regressions_test.dart](test/minio_regressions_test.dart#L135-L172)

## Virtual-Host vs. Path-Style Addressing
The two addressing styles differ only in *where the bucket name goes*: path-style keeps the bucket in the path (`host/bucket/object`), while virtual-host style promotes the bucket to a DNS label (`bucket.host/object`). The selection is a single boolean, `pathStyle`, resolved inside `getRequestUrl`. When it is `false`, the bucket is prefixed onto `hostName` and the object becomes the entire path; when `true` (the default), the bucket leads the path and the object follows it.

| Dimension | Path-Style (default, `pathStyle: true`) | Virtual-Host (`pathStyle: false`) |
|---|---|---|
| URL shape | `https://s3-<region>.amazonaws.com/<bucket>/<key>` | `https://<bucket>.s3-<region>.amazonaws.com/<key>` |
| Bucket location | Path segment | DNS subdomain label |
| Default | Yes — matches upstream wire format | Opt-in, one setting away |
| Non-Amazon endpoints | Always path-style | Available but unusual |
| Migration cost | None — import swap only | Requires `pathStyle: false` |
| TLS wildcard concern | None | Bucket names with `.` are risky under wildcard certs |

The fork's stated compatibility goal is explicit in the source: upstream tested the endpoint *after* it had been regionalized, so its Amazon check never matched and every Amazon request silently went out path-style. The fork keeps that exact layout so that migrating is an import swap and not a change of the requests on the wire — virtual-host style is available but strictly opt-in.

A related helper, `isVirtualHostStyle(endpoint, useSSL, bucket)`, encodes the classic guard that virtual-host style is unsafe when SSL is on and the bucket name contains a dot (wildcard certificates only cover one label). It returns `false` for a null bucket, `false` for the dotted-bucket-over-TLS case, and otherwise defers to `isAmazonEndpoint`. Note that in this fork the live address decision is made inline by the `pathStyle` flag in `getRequestUrl`; `isVirtualHostStyle` remains as a documented predicate rather than the active switch.

Sources: [minio_client.dart](lib/src/minio_client.dart#L342-L366), [minio_helpers.dart](lib/src/minio_helpers.dart#L63-L73), [minio.dart](lib/src/minio.dart#L294-L295)

## AWS Partitions and Regional Endpoint Derivation
An S3 endpoint is not derivable from the region name alone, because AWS partitions use different top-level domains. The `awsS3Endpoint` table is the authoritative map from region to host, and it already encodes the two facts that make naive derivation wrong: China regions live under `amazonaws.com.cn`, and a handful of legacy regions use the older `s3-<region>` form (no dot) rather than `s3.<region>`. The `getS3Endpoint` function layers a safe fallback on top of that table.

```mermaid
flowchart LR
    R["region"] --> T{"in awsS3Endpoint table?"}
    T -- "Yes" --> E1["return mapped host<br/>(handles s3- vs s3. and .com.cn)"]
    T -- "No" --> C{"isChinaRegion?<br/>(starts with cn-)"}
    C -- "Yes" --> E2["s3.&lt;region&gt;.amazonaws.com.cn"]
    C -- "No" --> E3["s3.&lt;region&gt;.amazonaws.com"]
```

The fallback matters because of upstream issue #38: upstream returned the global `s3.amazonaws.com` for any region missing from its table, and the global endpoint only accepts `us-east-1` signatures — so a request signed for, say, `ap-southeast-4` was rejected with *"The authorization header is malformed; the region is wrong; expecting 'us-east-1'."* The fork instead derives the canonical regional host, which is exactly what the signature claims. The regression test confirms an unmapped region like `ap-southeast-4` now resolves to `s3.ap-southeast-4.amazonaws.com` rather than the global host.

| Region example | Partition / TLD | Resolved endpoint | Source of truth |
|---|---|---|---|
| `us-east-1` | AWS Commercial (`.amazonaws.com`) | `s3.amazonaws.com` (global) | table |
| `ap-northeast-1` | AWS Commercial | `s3-ap-northeast-1.amazonaws.com` (legacy `s3-`) | table |
| `ap-southeast-4` | AWS Commercial (unmapped) | `s3.ap-southeast-4.amazonaws.com` | derived fallback |
| `cn-north-1` | AWS China (`.amazonaws.com.cn`) | `s3.cn-north-1.amazonaws.com.cn` | table |
| `cn-some-new-region` | AWS China (unmapped) | `s3.<region>.amazonaws.com.cn` | `isChinaRegion` fallback |

Two predicates support the resolution logic. `isAmazonEndpoint` recognizes both the exact global strings and any host that starts with `s3.` or `s3-` and ends with `.amazonaws.com` or `.amazonaws.com.cn` — a deliberate broadening over upstream, which matched only two exact strings and therefore never recognized regional hosts like `s3-ap-northeast-1.amazonaws.com` as Amazon. `isGlobalAmazonEndpoint` narrows to the two partition-wide hosts (`s3.amazonaws.com` and `s3.cn-north-1.amazonaws.com.cn`) that are the *only* ones rewritten into a regional host.

Sources: [minio_s3.dart](lib/src/minio_s3.dart#L1-L62), [minio_helpers.dart](lib/src/minio_helpers.dart#L41-L61), [minio_regressions_test.dart](test/minio_regressions_test.dart#L285-L308)

## Coupling Region to Host and Signature
Because the host is derived from the effective region, region resolution is not an independent concern — it is upstream of endpoint resolution. In `_request`, the region is resolved in priority order: an explicit argument, then the per-bucket cached region from `getBucketRegion`, then `minio.region`, then `us-east-1`. That single `region` value is passed both into `getBaseRequest` (which builds the URL via `getRequestUrl`) and into `signV4`, guaranteeing the signed scope and the addressed host agree. `getBaseRequest` then derives the signed `host` header directly from the finished URL's authority (`request.headers['host'] = url.authority`), closing the loop between address and signature.

When the server disagrees about the region, the `AuthorizationHeaderMalformed` recovery path re-enters this same pipeline with the corrected region: it caches the server-named region for the bucket and re-issues `_request`, which re-derives both host and signature. The regression test asserts the first attempt is signed for the configured region, the retry for the region the server named, and the retried host reflects the corrected region — a concrete demonstration that host and signature move together.

Sources: [minio_client.dart](lib/src/minio_client.dart#L149-L185), [minio_client.dart](lib/src/minio_client.dart#L277-L308), [minio_client.dart](lib/src/minio_client.dart#L214-L250), [minio.dart](lib/src/minio.dart#L544-L577), [minio_regressions_test.dart](test/minio_regressions_test.dart#L175-L216)

## Host, Port, and Scheme Overrides
The override parameters on `getRequestUrl` exist for one scenario: a caller presigning for a *public* address that differs from the one the client itself talks to — behind a proxy or CDN (upstream issue #101). The rule is asymmetric and deliberate. An explicit `host` override is the caller's decision and is **never** rewritten, even when it names a global Amazon endpoint: `hasHostOverride` short-circuits the regionalization step so a caller who presigns for a public host gets exactly that host. Because `getBaseRequest` derives the signed `host` header from the same overridden URL, the override flows into both the URL and the signature, so they can never disagree.

| Parameter | Default | Effect on resolution |
|---|---|---|
| `host` | `minio.endPoint` | Replaces the host verbatim; suppresses global-endpoint regionalization |
| `port` | `minio.port` | Overrides the port in the assembled `Uri` |
| `useSSL` | `minio.useSSL` | Selects `https` vs `http` scheme |

These overrides surface on `presignedUrl`, `presignedPutObject`, and the POST-policy path, and are documented as "the public address of the server, when it differs from the one the client talks to." The full presigning flow, including POST policy construction, is detailed in [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides).

Sources: [minio_client.dart](lib/src/minio_client.dart#L320-L340), [minio.dart](lib/src/minio.dart#L1276-L1302), [minio.dart](lib/src/minio.dart#L1334-L1379)

## Where to Go Next
With endpoint resolution understood, the natural next step is the signing layer that consumes the resolved host — read [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction) to see how the canonical request is built from this URL. For the region-caching and retry machinery that feeds `effectiveRegion`, continue to [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery). To see the override parameters in full presigning and POST-policy context, turn to [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides).