This page dissects the cryptographic core of the client: how every outbound HTTP request is transformed into a deterministic, verifiable **AWS Signature Version 4** artifact. It covers the four-stage derivation pipeline (canonical request → string to sign → signing key → signature), the payload-hashing policy that decides between a real SHA-256 digest and the `UNSIGNED-PAYLOAD` sentinel, and the three distinct signing modes the library supports — header-based authorization, presigned URLs, and POST-policy uploads. Understanding this layer is prerequisite to reasoning about region recovery, endpoint addressing, and multipart integrity, all of which depend on the exact bytes fed into the signer.

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L1-L30)

## The Four-Stage Derivation Pipeline
AWS SigV4 is not a single hash but a **nested chain of HMAC-SHA256 operations** whose correctness depends on byte-exact canonicalization at every stage. The orchestrator `signV4` reads the already-computed payload hash from the `x-amz-content-sha256` header, derives the set of signed headers, builds the canonical request, and then feeds that through three more transformations to arrive at the final hex signature. The diagram below shows the data flow; each box corresponds to a dedicated function in `minio_sign.dart`.

```mermaid
flowchart TD
    A["Request + x-amz-content-sha256"] --> B["getSignedHeaders()"]
    A --> C["getCanonicalRequest()"]
    B --> C
    C --> D["getStringToSign()"]
    D --> E["sha256Hex(canonicalRequest)"]
    F["secretKey + date + region"] --> G["getSigningKey()"]
    G --> H["Hmac-SHA256(signingKey, stringToSign)"]
    E --> D
    D --> H
    H --> I["Authorization header"]
```

The final `Authorization` header is assembled as a single line combining the algorithm identifier, the credential scope, the sorted signed-header list, and the hex signature. Note that `getSignedHeaders` is called twice conceptually — once to build the canonical request and once (via the same list) to render the `SignedHeaders=` field — guaranteeing the two never diverge.

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L10-L42)

## Payload Hashing: SHA-256 vs. UNSIGNED-PAYLOAD
Before a request is ever signed, the client must decide what value to place in `x-amz-content-sha256`. This decision is made once in the `MinioClient` constructor and applied uniformly on every request. The flag `enableSHA256` is `true` only when the client is **neither anonymous nor using SSL** — a deliberate design inherited from the upstream client that trades payload integrity for performance on TLS connections (where the transport already provides integrity) and skips hashing entirely for anonymous requests.

| Condition | `enableSHA256` | `x-amz-content-sha256` value | Integrity mechanism |
|---|---|---|---|
| Authenticated + plain HTTP | `true` | `sha256Hex(payload)` | SHA-256 body digest |
| Authenticated + HTTPS | `false` | `UNSIGNED-PAYLOAD` | TLS transport |
| Anonymous (no credentials) | `false` | `UNSIGNED-PAYLOAD` | None |

When `enableSHA256` is `false`, the uploader and multipart paths compensate by attaching a `Content-MD5` header per chunk, so the server still receives a per-part integrity check even though the envelope signature covers an unsigned payload. This fallback is visible in both the streaming uploader and the single-shot `uploadPart` path.

Sources: [minio_client.dart](lib/src/minio_client.dart#L109-L127), [minio_client.dart](lib/src/minio_client.dart#L169-L175), [minio_uploader.dart](lib/src/minio_uploader.dart#L67-L75), [minio.dart](lib/src/minio.dart#L1456-L1459)

## Canonical Request Construction
The canonical request is the single most correctness-sensitive artifact: any deviation in whitespace, ordering, or encoding invalidates the signature. `getCanonicalRequest` assembles exactly six newline-joined components in the order AWS mandates — HTTP method, encoded resource path, canonical query string, canonical headers block, signed-header list, and the payload hash. Two helpers guarantee encoding fidelity: `encodePath` performs RFC 3986 path encoding with a curated set of unreserved characters (`-_.~/`) and special-cases space and `+` to `%20`, while `encodeCanonicalQuery` uses Dart's `Uri.encodeQueryComponent` and then normalizes `+` to `%20`.

```mermaid
flowchart LR
    M["METHOD (upper)"] --> R["encodePath(url)"]
    R --> Q["sorted encodeCanonicalQuery pairs joined by &"]
    Q --> H["lowercase header:value lines + trailing newline"]
    H --> S["semicolon-joined signed header names"]
    S --> P["hashedPayload"]
```

Query parameters are sorted by key before encoding, and headers are emitted in the sorted order produced by `getSignedHeaders`, lowercased. The trailing newline after the header block is significant: it is part of the canonical byte sequence, not cosmetic formatting.

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L44-L73), [minio_helpers.dart](lib/src/minio_helpers.dart#L267-L314)

## The String to Sign and the Credential Scope
The string to sign is a compact, human-auditable envelope that binds the canonical request to a specific date, region, and service. It concatenates the algorithm constant `AWS4-HMAC-SHA256`, the long-form ISO 8601 timestamp (`makeDateLong`), the credential scope, and the SHA-256 hex digest of the canonical request. The scope itself is `<YYYYMMDD>/<region>/s3/aws4_request`, produced by `getScope` and reused verbatim inside the `Credential=` field of the Authorization header, so the scope string is identical in both places by construction.

| Field | Source function | Format |
|---|---|---|
| Algorithm | `signV4Algorithm` constant | `AWS4-HMAC-SHA256` |
| Timestamp | `makeDateLong` | `YYYYMMDDTHHmmssZ` |
| Scope | `getScope` | `YYYYMMDD/region/s3/aws4_request` |
| Canonical hash | `sha256Hex` | 64-char lowercase hex |

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L75-L105), [minio_helpers.dart](lib/src/minio_helpers.dart#L123-L141), [utils.dart](lib/src/utils.dart#L11-L21)

## The Signing Key Derivation Chain
The signing key is never transmitted; it is derived locally through a four-step HMAC ratchet seeded with the secret key. Starting from `AWS4` + secretKey as the first HMAC key, each subsequent step hashes the previous digest with the date, region, service (`s3`), and the fixed terminator `aws4_request`. This means the same secret produces a different effective key for every day and every region, limiting the blast radius of any single derived key. The final signature is `Hmac-SHA256(signingKey, stringToSign)` rendered as lowercase hex.

```mermaid
flowchart TD
    K0["HMAC(AWS4+secret, date)"] --> K1["HMAC(k1, region)"]
    K1 --> K2["HMAC(k2, 's3')"]
    K2 --> K3["HMAC(k3, 'aws4_request')"]
    K3 --> SIG["HMAC(signingKey, stringToSign) → hex"]
```

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L94-L101), [utils.dart](lib/src/utils.dart#L23-L25)

## Presigned URLs: Query-String Signing
Presigned URLs move the signature from the `Authorization` header into the query string, which is what allows a browser or third party to perform an authenticated operation without possessing the secret. `presignSignatureV4` injects the `X-Amz-*` parameters (`Algorithm`, `Credential`, `Date`, `Expires`, `SignedHeaders`, and optionally `Security-Token`) into the URL, then signs with the sentinel `UNSIGNED-PAYLOAD` — the payload is never part of a presigned request. Expiry is bounded to the AWS-allowed window of 1 second to 7 days (`604800` seconds), enforced before any cryptographic work begins.

| Presign parameter | Value |
|---|---|
| `X-Amz-Algorithm` | `AWS4-HMAC-SHA256` |
| `X-Amz-Credential` | `accessKey/scope` |
| `X-Amz-Expires` | 1 … 604800 seconds |
| `X-Amz-SignedHeaders` | sorted, semicolon-joined |
| Payload hash | `UNSIGNED-PAYLOAD` (constant) |

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L107-L154), [minio.dart](lib/src/minio.dart#L1338-L1380)

## POST-Policy Signing
The third signing mode targets browser-based multipart form uploads, where the policy document (not the request) is what gets signed. `postPresignSignatureV4` is a thin specialization: it derives the same signing key and returns `Hmac-SHA256(signingKey, base64Policy)`. Because the policy is Base64-encoded JSON, the signature covers the exact `policy` form field the browser will submit, and the credential scope is injected into the form data separately so the server can reconstruct the same key.

Sources: [minio_sign.dart](lib/src/minio_sign.dart#L156-L165), [minio.dart](lib/src/minio.dart#L1231-L1252)

## Where Signing Fits in the Request Lifecycle
Signing is the penultimate step before the request leaves the process. The client resolves credentials (refreshing temporary STS tokens if a provider is configured), resolves the bucket region, builds the base request and URL, computes the payload hash, stamps `x-amz-date` and `x-amz-content-sha256`, and only then calls `signV4` to produce the `Authorization` header. Cancellation is checked *before* signing so a cancelled token never triggers credential resolution or key derivation — a property that matters for both security and resource cleanup.

Sources: [minio_client.dart](lib/src/minio_client.dart#L129-L186)

## Summary and Next Steps
The signing layer is a pure, deterministic function of (request, credentials, date, region): identical inputs always yield identical signatures, which is precisely what makes the hermetic presigned-URL tests possible without a live server. The payload-hashing policy, the six-part canonical request, and the four-step key ratchet together form the contract every S3-compatible server verifies.

To continue building the mental model of the request path, read [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery) next, which shows how a region mismatch detected *after* signing triggers a re-sign and retry. For how the signed `host` header and resource path are derived from the endpoint, see [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). Presigned and POST-policy usage from a caller's perspective is covered in [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides).