This page covers the three browser-facing credential-delegation mechanisms the client exposes: time-limited **presigned URLs** for individual HTTP methods, **POST policies** for controlled multipart-form uploads, and the **host/port/useSSL override** parameters that let a signature target a public address (proxy, CDN, load balancer) different from the one the SDK itself talks to. All three share a single principle: the address that appears in the URL and the address that is cryptographically signed are derived from the *same* request object, so they can never disagree.

Sources: [minio.dart](lib/src/minio.dart#L1146-L1379), [minio_client.dart](lib/src/minio_client.dart#L310-L384)

## The Presigning Surface: Four Entry Points
The public API offers a small family of presigning methods that all funnel into one generic implementation. `presignedGetObject` and `presignedPutObject` are thin, validated wrappers that fix the HTTP method to `GET` or `PUT` respectively, while `presignedUrl` accepts any method (`GET`, `PUT`, `HEAD`, `DELETE`) plus arbitrary request parameters and an explicit issuance `requestDate`. A fourth method, `objectUrl`, returns an **unsigned** URL and exists only to point at an object for readers who already have bucket access — it deliberately carries no signature.

| Method | HTTP verb | Signed? | Extra parameters |
| --- | --- | --- | --- |
| `presignedGetObject` | `GET` | Yes | `respHeaders`, `requestDate`, host/port/useSSL |
| `presignedPutObject` | `PUT` | Yes | host/port/useSSL |
| `presignedUrl` | Any | Yes | `reqParams`, `resource`, `requestDate`, host/port/useSSL |
| `objectUrl` | (none) | **No** | — |

Sources: [minio.dart](lib/src/minio.dart#L1155-L1179), [minio.dart](lib/src/minio.dart#L1284-L1323)

## Presigned URL Construction and the Expiry Contract
`presignedUrl` normalizes inputs before signing: it rejects a negative `expires`, defaults the lifetime to **seven days** (`24*60*60*7` seconds), defaults `requestDate` to the current UTC time, and resolves the client's credentials via `resolveCredentials()` so that dynamically-supplied or STS tokens are in place before the signature is computed. It then resolves the bucket region, builds a base request through `getBaseRequest`, and hands everything to `presignSignatureV4`.

The signing routine enforces the S3 expiry bounds — **at least 1 second and at most 604800 seconds (7 days)** — throwing `MinioExpiresParamError` otherwise. It assembles the `X-Amz-*` query parameters (`Algorithm`, `Credential`, `Date`, `Expires`, `SignedHeaders`, and `Security-Token` when a session token exists), computes the canonical request with an `UNSIGNED-PAYLOAD` marker, derives the signing key, and appends `X-Amz-Signature` to the URL.

```mermaid
flowchart TD
    A["presignedUrl(method, bucket, object)"] --> B["validate bucket/object/expires"]
    B --> C["resolveCredentials() + getBucketRegion()"]
    C --> D["getBaseRequest(host, port, useSSL)"]
    D --> E["presignSignatureV4"]
    E --> F["X-Amz-* query params + UNSIGNED-PAYLOAD"]
    F --> G["URL + X-Amz-Signature"]
```

Sources: [minio.dart](lib/src/minio.dart#L1338-L1380), [minio_sign.dart](lib/src/minio_sign.dart#L107-L154)

## POST Policies: Controlled Form Uploads
Where a presigned PUT fixes only the object name, a **POST policy** lets the signer attach restrictions on the object key (exact or prefix), bucket, `Content-Type`, and an allowed `Content-Length` range. The `PostPolicy` builder accumulates both a `policy` document (with a `conditions` list and an `expiration`) and a matching `formData` map; each setter (`setKey`, `setKeyStartsWith`, `setBucket`, `setContentType`, `setContentLengthRange`) adds a condition and mirrors the value into the form fields the browser will submit.

`presignedPostPolicy` refuses anonymous clients, resolves credentials, and fills in the mandatory AWS fields — `x-amz-date`, `x-amz-algorithm` (`AWS4-HMAC-SHA256`), `x-amz-credential` (scoped by region and date), and `x-amz-security-token` when present. It base64-encodes the policy, signs it with `postPresignSignatureV4` (an HMAC over the base64 policy using the region/date signing key), and returns a `PostPolicyResult` containing the `postURL` and the completed `formData`.

| Setter | Condition type | Form field |
| --- | --- | --- |
| `setKey` | `eq $key` | `key` |
| `setKeyStartsWith` | `starts-with $key` | `key` (prefix) |
| `setBucket` | `eq $bucket` | `bucket` |
| `setContentType` | `eq $Content-Type` | `Content-Type` |
| `setContentLengthRange` | `content-length-range` | (none) |

Sources: [minio_models.dart](lib/src/minio_models.dart#L135-L193), [minio.dart](lib/src/minio.dart#L1188-L1274), [minio_sign.dart](lib/src/minio_sign.dart#L156-L165)

## Custom Host, Port, and Scheme Overrides
Every presigning method accepts optional `host`, `port`, and `useSSL` arguments. These exist for the common deployment where the SDK talks to an internal endpoint but the generated URL must point at a **public** address — a reverse proxy, CDN, or load balancer. The override flows into `getRequestUrl`, which builds the `Uri` from the effective scheme, host, and port, and `getBaseRequest` then sets the signed `host` header from that same URL's authority. Because both the URL and the signed host come from one source, the signature and the address are guaranteed consistent.

Two behaviors are deliberate: an **explicit host override is never rewritten**, even if it names a global Amazon endpoint — the caller's choice is honored verbatim; and the effective region defaults to `us-east-1` when none is set, avoiding the upstream null-region crash. For POST policies the same override is applied to both the returned `postURL` and (implicitly) the region used for signing, and the port is omitted from the URL when it is the scheme default (80 or 443).

```mermaid
flowchart LR
    subgraph Overrides
      H["host?"]
      P["port?"]
      S["useSSL?"]
    end
    Overrides --> U["getRequestUrl -> Uri(scheme,host,port)"]
    U --> R["getBaseRequest sets host header = url.authority"]
    R --> SIG["signature covers that host"]
    SIG --> OUT["URL and signature agree"]
```

Sources: [minio_client.dart](lib/src/minio_client.dart#L277-L384), [minio.dart](lib/src/minio.dart#L1181-L1273)

## Behavioral Guarantees and Testing
The presigned-URL tests are fully hermetic: they build and sign URLs without any network or server, using `package:test`'s own `test` (deliberately hiding the server-aware wrapper). They confirm the happy paths for GET and PUT and that a negative `expires` throws a `MinioError`. The web upload example demonstrates the intended browser flow — noting that on the web the access key is signed in the browser and therefore visible, so a presigned URL should be used for anything sensitive, and that CORS must permit the page origin.

Sources: [minio_presigned_url_test.dart](test/minio_presigned_url_test.dart#L1-L36), [web_upload_example.dart](example/web_upload_example.dart#L23-L67)

## Where to Go Next
To understand the signature math these URLs rely on, read [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction). For how the override interacts with virtual-host vs. path-style addressing and AWS partitions, see [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). The credential resolution that presigning depends on is covered in [Dynamic Credential Providers and Temporary STS Token Refresh](13-dynamic-credential-providers-and-temporary-sts-token-refresh).