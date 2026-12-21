/// The typed v8 client of the package.
///
/// [Minio] returns the kernel's [Result] and takes the ambient
/// [ZfaContext] on every operation, so a call can be cancelled or
/// time-boxed and a failure arrives as an [AppFailure].
///
/// The upstream-shaped implementation this fork maintains is an internal
/// detail of `src/`: it is not exported from any public library.
library;

export 'src/minio_cancellation.dart';
export 'src/minio_core.dart';
export 'src/minio.dart' show MinioCredentials, MinioCredentialsProvider;
export 'src/minio_errors.dart';
export 'src/minio_poller.dart';
export 'src/minio_result_client.dart';
export 'src/minio_stream.dart';
