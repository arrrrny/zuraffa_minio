A MinIO or S3 client normally signs every request with one fixed pair of keys. That model breaks the moment the keys are **temporary**: an STS session expires, and a long-running upload or a mobile app that stays open for hours starts failing with `403 InvalidToken` in the middle of a transfer. This page documents how `zuraffa_minio` answers that — upstream issue #94 — by letting a caller-supplied callback resolve credentials at signing time, caching them for a bounded TTL, and propagating the resulting session token to every surface a signature can reach. The scope is the credential lifecycle only: the signature algorithm itself, the request pipeline's region recovery, and the transfer strategies are covered on their own pages and referenced where they touch credentials.

Sources: [minio.dart](lib/src/minio.dart#L24-L52), [spec.md](specs/002-upstream-fork/spec.md#L167-L168)

## The Model: A Credential Set and a Resolver

The design rests on two small types. `MinioCredentials` is a plain value object holding exactly what a SigV4 signature needs — an access key, a secret key, and an optional session token — and `MinioCredentialsProvider` is a typedef for an asynchronous function that returns one. There is no base class to extend and no interface to implement: any closure that eventually produces a `MinioCredentials` is a provider, which is what makes an STS SDK call, a Cognito identity lookup, or a metadata-service probe equally usable.

| Type | Shape | Responsibility |
| --- | --- | --- |
| `MinioCredentials` | `accessKey`, `secretKey`, `sessionToken?` | The value that is signed with; `sessionToken` is `null` for long-lived keys |
| `MinioCredentialsProvider` | `Future<MinioCredentials> Function()` | Fetches fresh credentials; called by the client, never by application code |

Sources: [minio.dart](lib/src/minio.dart#L24-L52)

## Two Construction Paths

The client keeps the upstream constructor intact and adds a second named constructor. `Minio(...)` still requires `accessKey` and `secretKey` — a deliberate compile-time guard, because a client whose keys were forgotten signs with an empty key and becomes anonymous without saying so — but it now also accepts an optional `credentialsProvider` and a `credentialsTtl`. `Minio.withCredentialsProvider(...)` is the path for a client that owns no static keys at all: it forwards empty strings to the private constructor and never asks the caller for placeholders.

```dart
// Static keys, optionally refreshed by a provider
final minio = Minio(
  endPoint: 's3.amazonaws.com',
  region: 'eu-central-1',
  accessKey: 'YOUR-ACCESSKEYID',
  secretKey: 'YOUR-SECRETACCESSKEY',
  credentialsProvider: () async {
    final session = await assumeRoleWithWebIdentity();
    return MinioCredentials(
      accessKey: session.accessKey,
      secretKey: session.secretKey,
      sessionToken: session.sessionToken,
    );
  },
);

// No static keys at all
final dynamic = Minio.withCredentialsProvider(
  endPoint: 's3.amazonaws.com',
  region: 'eu-central-1',
  credentialsProvider: () async => fetchSessionFromMetadataService(),
);
```

Both paths converge on one private constructor that stores the static keys as `_staticCredentials` and keeps the provider, the TTL, and the last resolution in fields. The precedence rule is simple and total: **once a provider has resolved, its result wins over the static keys** for the access key, the secret key, and the session token.

Sources: [minio.dart](lib/src/minio.dart#L61-L121), [minio.dart](lib/src/minio.dart#L123-L159), [CHANGELOG.md](CHANGELOG.md#L50-L59)

## The Resolution Lifecycle

`resolveCredentials()` is the single decision point, and its logic is a three-step gate: if no provider is configured, return the static credentials immediately; if a previous resolution exists and is younger than `credentialsTtl`, return it without calling the provider; otherwise await the provider, store the result with a fresh timestamp, and return it. `refreshCredentials()` is the escape hatch — it nulls both cached fields and resolves again, so a caller that *knows* a session died (a `403` from a token that expired mid-flight, a logout event) does not have to wait out the TTL.

```mermaid
flowchart TD
    A[resolveCredentials] --> B{provider configured?}
    B -- no --> C[return static credentials]
    B -- yes --> D{cached and younger than TTL?}
    D -- yes --> E[return cached credentials]
    D -- no --> F[await provider]
    F --> G[store result and timestamp]
    G --> H[return fresh credentials]
```

Two properties of this gate matter in practice. First, resolution is **lazy**: constructing a client never calls the provider, so a client can be built at application start long before any network access is available. Second, the cache is **time-based, not call-count-based**: a burst of requests inside the TTL window triggers exactly one provider call, while a quiet client re-resolves on the first request after the window closes.

Sources: [minio.dart](lib/src/minio.dart#L241-L278)

## Where Resolution Happens: The Signing Path

Resolution is wired into the narrowest possible place — the private `_request` method of `MinioClient`, which every operation funnels through. The order there is load-bearing: cancellation is checked first so that a cancelled request resolves nothing and opens no socket, then credentials are resolved, then the region is determined, then the request is built, and only then are `x-amz-date`, `x-amz-content-sha256`, the `x-amz-security-token` header, and the `authorization` header attached. Because `signV4` reads `minio.accessKey` and `minio.secretKey` through the getters, the signature and the token header are guaranteed to describe the same credential set.

```mermaid
sequenceDiagram
    participant App
    participant Minio
    participant Client as MinioClient
    participant Sign as signV4
    App->>Minio: putObject(...)
    Minio->>Client: request(method, bucket, object)
    Client->>Minio: throwIfCancelled()
    Client->>Minio: resolveCredentials()
    Note over Minio: provider called only if cache is stale
    Client->>Client: build request, x-amz-date, sha256
    Client->>Client: x-amz-security-token = sessionToken
    Client->>Sign: signV4(minio, request, date, region)
    Sign-->>Client: authorization header
    Client-->>App: response
```

A consequence worth internalizing: a client built with a provider is **never treated as anonymous**, even before the first resolution. `MinioClient` computes `anonymous` as "no provider *and* both static keys empty", which is what allows `Minio.withCredentialsProvider` to exist without placeholder keys, and it also keeps `enableSHA256` consistent with that decision.

Sources: [minio_client.dart](lib/src/minio_client.dart#L109-L120), [minio_client.dart](lib/src/minio_client.dart#L129-L186), [minio_sign.dart](lib/src/minio_sign.dart#L10-L30)

## Three Surfaces of the Session Token

A temporary credential is only useful if the token travels with the signature everywhere the client can produce one. The codebase covers three distinct surfaces, and they are not interchangeable — each is a different wire format.

| Surface | Where the token goes | Code path |
| --- | --- | --- |
| Ordinary request | `x-amz-security-token` header | `MinioClient._request` |
| Presigned URL | `X-Amz-Security-Token` query parameter | `presignSignatureV4` |
| Presigned POST policy | `$x-amz-security-token` policy condition | `presignedPostPolicy` |

The presigned paths resolve credentials explicitly before signing rather than relying on `_request`, because they never pass through it: `presignedUrl` awaits `resolveCredentials()` immediately before it computes the region and builds the request, and `presignedPostPolicy` does the same before it writes `$accessKey/...` and `$secretKey` into the policy. This closed a real defect in which a provider-only client signed its presigned URLs with an empty access key.

One asymmetry to be aware of: in the POST policy path the session token is added to the policy **conditions** but not to the returned `formData` map, so a caller generating a browser upload form with temporary credentials must add the `x-amz-security-token` field to the form themselves. The presigned URL path has no such gap — the token is merged into the query parameters that are signed.

Sources: [minio_client.dart](lib/src/minio_client.dart#L169-L182), [minio_sign.dart](lib/src/minio_sign.dart#L122-L140), [minio.dart](lib/src/minio.dart#L1338-L1380), [minio.dart](lib/src/minio.dart#L1188-L1250), [CHANGELOG.md](CHANGELOG.md#L140-L146)

## Long Transfers: Many Requests, One Credential Set

The reason a provider matters more here than in a CRUD app is that a single logical operation can become dozens of signed requests. Every part of a multipart upload is a separate `PUT` that goes through `client.request`, and a parallel range download issues one ranged `GET` per chunk through `requestStream` — both of which land in `_request` and therefore both of which resolve credentials. The TTL cache is what keeps this cheap: with the default five-minute window, a hundred-part upload that finishes in two minutes asks the provider once, and the same session token is used for the create, every part, and the completion call.

| Operation | Signed requests | Resolution points |
| --- | --- | --- |
| `putObject` (single PUT) | 1 | `_request` |
| `putObject` (multipart, `maxParallelUploads: n`) | create + n parts + complete | `_request`, once per part |
| `getObject(parallelism: n)` | 1 HEAD + n ranged GETs | `_request` / `requestStream` |
| `presignedGetObject` / `presignedUrl` | 0 (local computation) | explicit `resolveCredentials()` |
| `presignedPostPolicy` | 0 (local computation) | explicit `resolveCredentials()` |

The practical risk is the opposite of the naive one: a session that expires **between** two parts of the same upload. Because resolution happens per request, the next part picks up a fresh session automatically — provided the provider can still mint one — while the already-uploaded parts remain valid, since S3 multipart uploads are keyed by upload ID and not by the credential that created them.

Sources: [minio_uploader.dart](lib/src/minio_uploader.dart#L227-L249), [minio.dart](lib/src/minio.dart#L683-L719), [minio.dart](lib/src/minio.dart#L585-L614)

## Tuning and Operating the Provider

Choosing `credentialsTtl` is a trade between provider load and staleness. Set it comfortably below the real lifetime of the session the provider returns — a five-minute default suits one-hour STS sessions, while a fifteen-minute session wants a two- or three-minute TTL. Note that the TTL measures **age since resolution**, not remaining lifetime, so the provider itself is responsible for refusing to hand out an already-expired session.

| Setting | Default | Effect |
| --- | --- | --- |
| `credentialsTtl` | 5 minutes | How long a resolved set is reused before the provider is consulted again |
| `credentialsProvider` | `null` | `null` means static keys only; `resolveCredentials()` returns them without work |
| `refreshCredentials()` | — | Discards the cache and resolves now; a no-op when no provider is configured |

Two behaviours follow from the implementation and are worth designing around. The getters `accessKey`, `secretKey`, and `sessionToken` report the **last resolved** set when a provider exists, falling back to the static values only when nothing has resolved yet — so reading them before the first request yields the constructor's keys, not the provider's. And the cache holds no in-flight marker: if several requests are issued concurrently with an empty or expired cache, each one may await the provider, so a provider that is expensive or rate-limited should coalesce its own calls rather than expecting the client to do it.

Sources: [minio.dart](lib/src/minio.dart#L183-L233), [minio.dart](lib/src/minio.dart#L253-L278), [README.md](README.md#L191-L218)

## Verifying the Behaviour

The provider contract is covered by hermetic tests that never need a server for the cache logic and need one only to prove the signature is accepted. One test asserts that the provider is consulted and that all three getters follow the resolved set after `refreshCredentials()`; another asserts that two `resolveCredentials()` calls inside a one-hour TTL produce exactly one provider call; a third performs a real `listBuckets()` against the test server and asserts the provider was called at least once, which is only possible if the client signed with the resolved keys; a fourth generates a presigned URL and asserts the resolved access key appears in the credential scope. The README snippets, including the provider example, are compiled as part of the suite, so the documented shape cannot drift from the API.

Sources: [minio_features_test.dart](test/minio_features_test.dart#L103-L203), [readme_test.dart](test/readme_test.dart#L78-L91), [helpers.dart](test/helpers.dart#L67-L85)

## Where to Go Next

The signature that consumes these credentials — canonical request construction, payload hashing, and the signing key derivation — is dissected in [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction). For the full path a request takes after resolution, including the region retry that re-signs a rejected request, see [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery). The presigned surfaces, including host and port overrides, are covered in depth in [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides). To see why per-request resolution matters, read [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution) and [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly). Client construction basics and static keys are in [Quick Start: Client Initialization, Credentials, and Your First Object Transfer](2-quick-start-client-initialization-credentials-and-your-first-object-transfer), and the provenance of this behaviour in the fork's issue ledger is in [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).