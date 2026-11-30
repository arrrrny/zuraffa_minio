Every S3 operation in this client — from a one-line `statObject` to a streamed multipart part — funnels through a single private method, `MinioClient._request`. That method is the **narrow waist** of the library: it resolves credentials, decides which region to sign for, builds the URL, computes the AWS Signature V4 header, and sends the bytes. Wrapped around it, the public `request` method adds a single, precisely-scoped recovery behavior: when the server rejects a request because it was signed for the wrong region, the client re-signs and re-sends **once** with the region the server names, then remembers that region for the bucket. This page dissects that pipeline stage by stage, explains the precedence rules that govern region selection, and documents the `AuthorizationHeaderMalformed` recovery loop that keeps cross-region buckets working without manual configuration.

Sources: [minio_client.dart](lib/src/minio_client.dart#L129-L250), [minio.dart](lib/src/minio.dart#L544-L577)

## The Anatomy of a Single Request

The pipeline is best understood as a sequence of ordered stages, each with a single responsibility and a well-defined failure mode. The diagram below shows the stages inside `_request`, in the exact order they execute, together with the branch points that can short-circuit the flow before any bytes leave the process.

```mermaid
flowchart TD
    A([_request called]) --> B[throwIfCancelled]
    B -->|cancelled| BX[throw MinioRequestCancelledError]
    B --> C[resolveCredentials]
    C --> D{bucket != null?}
    D -->|yes| E[region = getBucketRegion bucket]
    D -->|no| F[region = minio.region or us-east-1]
    E --> F
    F --> G[getBaseRequest: build URL + host header]
    G --> H[compute sha256 or UNSIGNED-PAYLOAD]
    H --> I[sign V4 with region]
    I --> J[httpClient.send]
    J --> K([StreamedResponse + region])
```

The ordering is not incidental. Cancellation is checked **first**, before credentials are resolved and before any network activity, so a cancelled token guarantees that nothing is signed and nothing is transmitted. Credentials are resolved **second**, because the signing key and the `x-amz-security-token` header both depend on the freshly resolved access key, secret key, and session token. Only then is the region decided, the URL built, and the signature computed. Sources: [minio_client.dart](lib/src/minio_client.dart#L140-L185), [minio.dart](lib/src/minio.dart#L253-L289)

The `_request` method returns a record — `({StreamedResponse response, String region})` — that pairs the raw HTTP response with the **region that was actually used to sign it**. That returned region is the linchpin of the recovery mechanism: the caller compares it against the region the server demands to decide whether a retry is warranted. Sources: [minio_client.dart](lib/src/minio_client.dart#L129-L186)

### Stage-by-Stage Responsibility

| Stage | Method | Responsibility | Failure / Short-circuit |
|-------|--------|----------------|-------------------------|
| 1. Cancellation gate | `throwIfCancelled` | Abort before signing if token is cancelled | Throws `MinioRequestCancelledError` |
| 2. Credential resolution | `resolveCredentials` | Refresh temporary STS credentials if stale | Provider error propagates |
| 3. Region selection | `getBucketRegion` / `minio.region` | Pick the signing region | `MinioInvalidBucketNameError` |
| 4. URL construction | `getBaseRequest` → `getRequestUrl` | Build URI + derive `host` header | — |
| 5. Payload hashing | inline | SHA-256 or `UNSIGNED-PAYLOAD` | `UnsupportedError` on bad body |
| 6. Signing | `signV4` | Compute `authorization` header | — |
| 7. Transport | `httpClient.send` | Send bytes, return stream | HTTP error status |

Sources: [minio_client.dart](lib/src/minio_client.dart#L140-L185), [minio_helpers.dart](lib/src/minio_helpers.dart#L237-L262)

## Region Resolution Precedence

The single most subtle part of the pipeline is deciding **which region to sign for**, because the signature, the `host` header, and — for Amazon endpoints — the very hostname of the request all derive from that one string. If they disagree, AWS rejects the request. The client enforces a strict precedence chain so that the three can never diverge.

```mermaid
flowchart TD
    A([need region for request]) --> B{region arg passed?}
    B -->|yes| Z[use it]
    B -->|no| C{bucket != null?}
    C -->|yes| D{_regionMap has bucket?}
    D -->|yes: server-confirmed| E[return cached region]
    D -->|no| F{configured minio.region != null?}
    F -->|yes| G[return configured region]
    F -->|no| H[GET ?location signed us-east-1]
    H --> I[parse LocationConstraint]
    I --> J[cache in _regionMap]
    J --> Z
    C -->|no bucket| K[minio.region or us-east-1]
    K --> Z
```

The precedence, from highest to lowest authority, is: an **explicit `region` argument** passed to the operation; a **server-confirmed region** held in `_regionMap`; the **configured `minio.region`**; and finally a **live `GetBucketLocation` probe** whose result is cached. The critical design decision is that a server-confirmed region **wins over the configured region** — because it is the only value known to be correct for that specific bucket, whereas the configured region is merely a default. Sources: [minio.dart](lib/src/minio.dart#L544-L577), [minio_client.dart](lib/src/minio_client.dart#L149-L155)

When the client must probe for a bucket's region, it issues a `GET` with the `location` sub-resource, and it deliberately signs that probe for `us-east-1` — the partition's default region that every S3 endpoint accepts for a location query. An empty `LocationConstraint` in the response is normalized to `us-east-1`, since that is S3's canonical representation of the default region. The result is written into `_regionMap` before being returned, so subsequent operations on the same bucket skip the probe entirely. Sources: [minio.dart](lib/src/minio.dart#L558-L576)

### The Region Cache

The cache itself is a plain `Map<String?, String>` named `_regionMap`, living on the `Minio` facade rather than on the per-request `MinioClient`. It is mutated in exactly three places, which together define its full lifecycle:

| Operation | Method | Effect on `_regionMap` |
|-----------|--------|------------------------|
| Populate via probe | `getBucketRegion` | `_regionMap[bucket] = location` |
| Populate via recovery | `cacheRegion` | `_regionMap[bucket] = region` |
| Invalidate on delete | `removeBucket` | `_regionMap.remove(bucket)` |

Sources: [minio.dart](lib/src/minio.dart#L301-L343), [minio.dart](lib/src/minio.dart#L1486-L1494)

The cache is invalidated when a bucket is removed, preventing a stale region from being applied to a subsequently recreated bucket of the same name. Note that the cache is keyed by the nullable bucket type, and only bucket-scoped requests consult it — a request with no bucket (for example `listBuckets`) always falls through to `minio.region ?? 'us-east-1'`. Sources: [minio.dart](lib/src/minio.dart#L149-L155), [minio.dart](lib/src/minio.dart#L1490-L1493)

## AuthorizationHeaderMalformed Recovery

The recovery loop is the reason a client configured for one region can transparently operate against a bucket that lives in another. When AWS receives a request signed for the wrong region, it responds with HTTP 400 and an `AuthorizationHeaderMalformed` error body that names the region it actually expected. The public `request` method detects exactly this condition and retries once.

```mermaid
sequenceDiagram
    participant Caller
    participant Request as request()
    participant Inner as _request()
    participant Server as S3 / MinIO

    Caller->>Request: method, bucket, ...
    Request->>Inner: first attempt (region = R1)
    Inner->>Server: signed request (region R1)
    Server-->>Inner: 400 AuthorizationHeaderMalformed <Region>R2</Region>
    Inner-->>Request: (response, R1)
    Request->>Request: _regionFromError → R2
    alt R2 != null and R2 != R1
        Request->>Request: cacheRegion(bucket, R2)
        Request->>Inner: retry (region = R2)
        Inner->>Server: re-signed request (region R2)
        Server-->>Inner: 200 OK
        Inner-->>Request: (response, R2)
    end
    Request-->>Caller: final MinioResponse
```

The detection is intentionally narrow. `_regionFromError` returns a region **only** when the status code is exactly `400`, the body contains the literal string `AuthorizationHeaderMalformed`, and a `<Region>…</Region>` element can be extracted via regular expression. Any other 400 — a genuine malformed request, a signature mismatch, a policy violation — is left untouched and propagates to the caller as a normal S3 error. This precision prevents the recovery path from masking real failures. Sources: [minio_client.dart](lib/src/minio_client.dart#L214-L250)

The retry is guarded by the condition `correctRegion != null && correctRegion != first.region`. This double guard is what makes the loop **bounded to a single retry**: if the server names a region, and that region differs from the one already tried, the client caches the new region and re-sends exactly once. If the retry also fails, its response is returned as-is — there is no second recovery attempt, so a misconfigured server can never trigger an infinite loop. Before retrying, the corrected region is written to the cache via `cacheRegion`, so **every subsequent request** for that bucket is signed correctly from the start, and the recovery cost is paid at most once per bucket per client lifetime. Sources: [minio_client.dart](lib/src/minio_client.dart#L222-L238), [minio.dart](lib/src/minio.dart#L337-L343)

### Why the Recovery Is Sometimes Unnecessary

The recovery loop is a safety net, not the primary mechanism. For the common case of a **global Amazon endpoint** (`s3.amazonaws.com`), the client already regionalizes the hostname from the effective region before the request is ever sent, via `getS3Endpoint`. That helper maps known regions to their canonical regional host and — crucially — synthesizes a correct regional host for **unknown** regions (`s3.<region>.amazonaws.com`) rather than falling back to the global endpoint. This is the fix for the class of bug where upstream fell back to `s3.amazonaws.com` for any unrecognized region, which AWS then rejected with precisely the `AuthorizationHeaderMalformed` error the recovery loop handles. In other words, correct endpoint construction prevents most wrong-region errors, and the recovery loop cleans up the remainder. Sources: [minio_client.dart](lib/src/minio_client.dart#L334-L358), [minio_s3.dart](lib/src/minio_s3.dart#L45-L62)

### Interaction with the Region Precedence Chain

The recovery loop and the precedence chain are two halves of one self-healing system. The `GetBucketLocation` probe handles the case where the client has no region information at all; the recovery loop handles the case where the client had *stale or wrong* region information (for example, a bucket moved between regions, or a region supplied by configuration that does not match reality). Both feed the same `_regionMap`, and both are subordinate to an explicit `region` argument, which is never second-guessed. Sources: [minio.dart](lib/src/minio.dart#L548-L556), [minio_client.dart](lib/src/minio_client.dart#L222-L224)

## The Streaming Path and Its Deliberate Asymmetry

Not every request goes through the recovering `request` method. `requestStream` calls `_request` directly and returns the raw `StreamedResponse` **without** the `AuthorizationHeaderMalformed` retry. This asymmetry is intentional: streaming operations (large object downloads, multipart part uploads) cannot be safely retried after their body stream has been partially consumed, so the client does not attempt it. The practical consequence is that streaming operations rely entirely on the region being correct on the first attempt — which is why the region cache and the endpoint regionalization described above matter even more on that path. Sources: [minio_client.dart](lib/src/minio_client.dart#L252-L275)

| Path | Entry point | Retries on wrong region? | Body replayable? |
|------|-------------|--------------------------|------------------|
| Buffered | `request` | Yes, once | Yes (payload held in memory) |
| Streaming | `requestStream` | No | No (stream consumed once) |

Sources: [minio_client.dart](lib/src/minio_client.dart#L188-L275)

## Verifying the Behavior

The regression suite pins each of these behaviors with a mock HTTP client, so the pipeline's contract is executable rather than merely documented. The wrong-region test asserts that the **first** request is signed for the configured region (`/ap-northeast-1/`), the **retry** is signed for the region the server named (`/us-east-1/`), and that exactly two requests are issued — a direct encoding of the "retry once, then stop" guarantee. The endpoint tests separately assert that an unmapped region keeps its regional host and that an Amazon endpoint without an explicit region no longer throws. Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L175-L217), [minio_regressions_test.dart](test/minio_regressions_test.dart#L285-L308)

## Where to Go Next

The request pipeline hands off URL construction and host selection to a dedicated resolver; to see how virtual-host versus path-style addressing and AWS partition detection feed the `host` header and the signed scope, continue to [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). For the cryptographic detail of how the region string becomes the signing key and the credential scope that the recovery loop rewrites, read [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction). To understand the credential and cancellation stages that bracket the pipeline, see [Dynamic Credential Providers and Temporary STS Token Refresh](13-dynamic-credential-providers-and-temporary-sts-token-refresh) and [Request Cancellation, Client Lifecycle Cleanup, and Custom TLS Clients](14-request-cancellation-client-lifecycle-cleanup-and-custom-tls-clients). For the broader flow this pipeline sits inside, return to [High-Level Architecture: From Public Facade to HTTP Transport and S3 Routing](5-high-level-architecture-from-public-facade-to-http-transport-and-s3-routing).