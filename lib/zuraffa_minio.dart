/// zuraffa_minio — a maintained fork of the `minio` package.
///
/// A pure Dart client for MinIO and Amazon S3 compatible object storage.
/// This library is the package's default entry point and is web-safe; the
/// `dart:io` only helpers live in `package:zuraffa_minio/io.dart`.
///
/// This is the typed v8 surface: [MinioResultClient] returns the kernel's
/// [Result] and takes the ambient [ZfaContext] on every operation, so a call
/// can be cancelled or time-boxed and a failure arrives as an [AppFailure].
///
/// The upstream-shaped, throwing API of the `minio` package is unchanged and
/// stays available through `package:zuraffa_minio/minio.dart`, so migrating
/// from `minio` is still an import swap:
///
/// ```dart
/// // Before
/// import 'package:minio/minio.dart';
/// // After (the drop-in, upstream-shaped API)
/// import 'package:zuraffa_minio/minio.dart';
/// ```
///
/// The S3 models keep their own library, `package:zuraffa_minio/models.dart`,
/// exactly as they did upstream, and are re-exported here so the types the
/// typed API names are available from this one import. The model named
/// `Object` is the exception: it stays hidden, because exporting it would
/// shadow `dart:core`'s `Object` in every file that imports this library.
library;

export 'minio.dart' hide Minio, MinioResultBoundary;

export 'models.dart' hide Object;

export 'src/minio_core.dart';

export 'src/minio_result_client.dart';
