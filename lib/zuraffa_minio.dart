/// zuraffa_minio — a maintained fork of the `minio` package.
///
/// A pure Dart client for MinIO and Amazon S3 compatible object storage.
/// This library is the package's default entry point and is web-safe; the
/// `dart:io` only helpers live in `package:zuraffa_minio/io.dart`.
///
/// This is the typed v8 surface: [Minio] returns the kernel's [Result] and
/// takes the ambient [ZfaContext] on every operation, so a call can be
/// cancelled or time-boxed and a failure arrives as an [AppFailure].
///
/// The S3 models keep their own library, `package:zuraffa_minio/models.dart`,
/// and are re-exported here so the types the typed API names are available
/// from this one import, including `S3Object` (the S3 `<Object>` payload,
/// renamed from the upstream `Object`). The upstream implementation types
/// `MinioUpstream`, `MinioClient`, `MinioResponse` and `MinioRequest` are
/// exported here so callers can name every type in the public surface.
library;

export 'minio.dart';

export 'models.dart';

export 'src/minio.dart'
    show
        MinioUpstream,
        MinioCoreBase,
        BucketOps,
        ObjectOps,
        MultipartOps,
        PresignedOps,
        ListOps;
export 'src/minio_client.dart' show MinioClient, MinioResponse, MinioRequest;

export 'src/minio_core.dart';
