/// The kernel types the typed surface names, re-exported for one import.
///
/// A consumer of `package:zuraffa_minio/zuraffa_minio.dart` writes
/// `Result<T, AppFailure>` and passes a `ZfaContext` without adding a
/// dependency of its own.
library;

export 'package:zuraffa_core/runtime.dart' show AppFailure, Result, ZfaContext;
