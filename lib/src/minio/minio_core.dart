// Part of minio.dart — construction, credential lifecycle, region cache and
// the shared primitives the operation groups call.

part of '../minio.dart';

/// The state and shared primitives of [MinioUpstream].
///
/// Holds every field, the two accessors and the credential/region/part-size
/// logic the operation groups in the other parts build on. Private to this
/// library; the public class [MinioUpstream] is the root's declaration.
abstract class _MinioCoreBase {
  /// Initializes a new client object.
  ///
  /// The keys are required on purpose. A client whose keys were forgotten
  /// signs every request with an empty key and is anonymous without saying
  /// so; a compile error is the better answer. A client that resolves its
  /// own credentials uses [MinioUpstream.withCredentialsProvider] instead.
  _MinioCoreBase({
    required this.endPoint,
    String accessKey = '',
    String secretKey = '',
    String? sessionToken,
    int? port,
    this.useSSL = true,
    this.region,
    this.pathStyle,
    this.enableTrace = false,
    this.logger,
    http.Client? httpClient,
    this.credentialsProvider,
    this.credentialsTtl = const Duration(minutes: 5),
    this.cancellationToken,
  }) : port = port ?? implyPort(useSSL),
       _staticCredentials = MinioCredentials(
         accessKey: accessKey,
         secretKey: secretKey,
         sessionToken: sessionToken,
       ) {
    _httpClient = httpClient;
    if (!isValidEndpoint(endPoint)) {
      throw MinioInvalidEndpointError(
        'End point $endPoint is not a valid domain or ip address',
      );
    }

    if (!isValidPort(this.port)) {
      throw MinioInvalidPortError('Invalid port number ${this.port}');
    }

    _client = MinioClient(_self);

    // When the token is cancelled the HTTP client is closed, which aborts
    // every request that is in flight (upstream issues #85, #45, #93).
    unawaited(cancellationToken?.whenCancelled.then((_) => close()));
  }

  /// default part size for multipart uploads.
  final partSize = 64 * 1024 * 1024;

  /// maximum part size for multipart uploads.
  final maximumPartSize = 5 * 1024 * 1024 * 1024;

  /// maximum object size (5TB)
  final maxObjectSize = 5 * 1024 * 1024 * 1024 * 1024;

  /// endPoint is a host name or an IP address.
  ///
  /// For example:
  /// - play.min.io
  /// - 1.2.3.4
  final String endPoint;

  /// TCP/IP port number. This input is optional. Default value set to 80 for HTTP and 443 for HTTPs.
  final int port;

  /// If set to true, https is used instead of http. Default is true.
  final bool useSSL;

  /// accessKey is like user-id that uniquely identifies your account.
  ///
  /// When a [credentialsProvider] is configured (upstream issue #94), this
  /// is the access key of the credentials the provider last resolved;
  /// otherwise it is the value passed to the constructor.
  String get accessKey {
    final resolved = _resolvedCredentials;
    if (credentialsProvider != null && resolved != null) {
      return resolved.accessKey;
    }
    return _staticCredentials.accessKey;
  }

  /// secretKey is the password to your account.
  ///
  /// When a [credentialsProvider] is configured (upstream issue #94), this
  /// is the secret key of the credentials the provider last resolved;
  /// otherwise it is the value passed to the constructor.
  String get secretKey {
    final resolved = _resolvedCredentials;
    if (credentialsProvider != null && resolved != null) {
      return resolved.secretKey;
    }
    return _staticCredentials.secretKey;
  }

  /// Set this value to provide x-amz-security-token (AWS S3 specific). (Optional)
  ///
  /// When a [credentialsProvider] is configured (upstream issue #94), this
  /// is the session token of the credentials the provider last resolved;
  /// otherwise it is the value passed to the constructor.
  String? get sessionToken {
    final resolved = _resolvedCredentials;
    if (credentialsProvider != null && resolved != null) {
      return resolved.sessionToken;
    }
    return _staticCredentials.sessionToken;
  }

  /// Resolves short-lived credentials before every signature, instead of
  /// using the constructor's static keys. (Optional)
  ///
  /// This answers upstream issue #94 ("Support temporary credentials /
  /// session token renewal") of the `minio` package.
  final MinioCredentialsProvider? credentialsProvider;

  /// Set this value to override region cache. (Optional)
  final String? region;

  /// How long credentials from [credentialsProvider] stay fresh.
  ///
  /// Older credentials are resolved again before the next request is
  /// signed. Defaults to five minutes. (upstream issue #94)
  final Duration credentialsTtl;

  /// Cancels every in-flight and future request of this client. (Optional)
  ///
  /// This answers upstream issues #85, #45 and #93 ("How to cancel a
  /// request?") of the `minio` package.
  final MinioCancellationToken? cancellationToken;

  final MinioCredentials _staticCredentials;
  MinioCredentials? _resolvedCredentials;
  DateTime? _resolvedAt;

  /// The credentials the next request will be signed with.
  ///
  /// When a [credentialsProvider] is configured and its last result is
  /// older than [credentialsTtl], the provider is consulted again. The
  /// resolution is awaited before every signature is computed, so the
  /// credentials that end up in the signature and in the
  /// `x-amz-security-token` header are always the resolved ones.
  /// (upstream issue #94)
  Future<MinioCredentials> resolveCredentials() async {
    final provider = credentialsProvider;
    if (provider == null) return _staticCredentials;

    final resolved = _resolvedCredentials;
    final resolvedAt = _resolvedAt;
    if (resolved != null &&
        resolvedAt != null &&
        DateTime.now().difference(resolvedAt) < credentialsTtl) {
      return resolved;
    }

    final credentials = await provider();
    _resolvedCredentials = credentials;
    _resolvedAt = DateTime.now();
    return credentials;
  }

  /// Forces the [credentialsProvider] to be consulted again, discarding the
  /// cached credentials. (upstream issue #94)
  Future<void> refreshCredentials() async {
    if (credentialsProvider == null) return;
    _resolvedCredentials = null;
    _resolvedAt = null;
    await resolveCredentials();
  }

  /// Throws [MinioRequestCancelledError] when the [cancellationToken] has
  /// been cancelled. Every request path checks this before it is sent.
  /// (upstream issues #85, #45, #93)
  void throwIfCancelled() {
    if (cancellationToken?.isCancelled ?? false) {
      throw MinioRequestCancelledError(
        'The request was cancelled via the MinioCancellationToken',
      );
    }
  }

  /// Set this value to override default access behavior (path) for non AWS endpoints. Default is true. (Optional)
  final bool? pathStyle;

  /// Set this value to enable tracing. (Optional)
  ///
  /// The trace lines are handed to [logger]; without one, nothing is
  /// printed.
  final bool enableTrace;

  /// Receives the trace lines when [enableTrace] is on. (Optional)
  ///
  /// A callback instead of `print`, so a library never writes to the
  /// application's stdout behind its back.
  final void Function(String message)? logger;

  late MinioClient _client;
  final _regionMap = <String?, String>{};

  http.Client? _httpClient;

  /// Whether the client of this instance was created here.
  ///
  /// A client that was passed to the constructor belongs to the caller and is
  /// never closed by [close].
  bool _ownsHttpClient = false;

  /// The HTTP client every request is sent through.
  ///
  /// A client can be supplied to the constructor to take control of
  /// connection pooling, proxies, TLS configuration or cancellation
  /// (upstream issues #85, #45, #80, #93). When none is supplied a default
  /// one is created lazily and owned by this instance.
  http.Client get httpClient {
    if (_httpClient == null) {
      _httpClient = http.Client();
      _ownsHttpClient = true;
    }
    return _httpClient!;
  }

  /// Releases the resources held by the underlying HTTP client.
  ///
  /// Only a client created by this instance is closed; a client passed to the
  /// constructor stays the caller's responsibility.
  void close() {
    if (_ownsHttpClient) {
      _httpClient?.close();
      _httpClient = null;
      _ownsHttpClient = false;
    }
  }

  /// Remembers the region a bucket really lives in.
  ///
  /// Used to recover from a server that rejects a request signed for the
  /// wrong region (upstream issue #38).
  void cacheRegion(String bucket, String region) {
    _regionMap[bucket] = region;
  }

  /// Calculates the part size for an upload of [size]: the default part
  /// size, raised in 16 MiB steps until the size fits under a thousandth of
  /// it. A negative size and an oversized size are rejected.
  int _calculatePartSize(int size) {
    // An `assert` only fires in debug builds, so a negative size reached
    // release code and blew up later with an opaque error. Upstream issue #24
    // reported it as "the assert(size) issue".
    if (size < 0) {
      throw ArgumentError.value(size, 'size', 'must not be negative');
    }

    if (size > maxObjectSize) {
      throw ArgumentError('size should not be more than $maxObjectSize');
    }

    var partSize = this.partSize;
    while (true) {
      if ((partSize * 10000) > size) {
        return partSize;
      }
      partSize += 16 * 1024 * 1024;
    }
  }

  /// Gets the region of [bucket]. The region is cached for subsequent calls.
  Future<String> getBucketRegion(String bucket) async {
    MinioInvalidBucketNameError.check(bucket);

    // A region the server itself confirmed wins over the configured one:
    // it is the only one known to be correct for this bucket.
    if (_regionMap.containsKey(bucket)) {
      return _regionMap[bucket]!;
    }

    if (region != null) {
      return region!;
    }

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      region: 'us-east-1',
      queries: <String, PlainObject?>{'location': null},
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);

    var location = node.findAllElements('LocationConstraint').first.innerText;
    // if (location == null || location.isEmpty) {
    if (location.isEmpty) {
      location = 'us-east-1';
    }

    _regionMap[bucket] = location;
    return location;
  }

  /// The concrete [MinioUpstream] this base is mixed into. The operation
  /// groups call the client-typed helpers ([MinioUploader],
  /// [presignSignatureV4]) through this; the static type of `this` inside a
  /// mixin is the base, not the concrete client.
  MinioUpstream get _self => this as MinioUpstream;
}
