part of '../minio_result.dart';

/// The typed kernel failure for a MinIO / S3 error.
///
/// The S3 status decides the variant: 401/403 is an authentication failure,
/// 404 a not-found, 429 a rate limit, 5xx a storage failure; anything else
/// keeps its message as a storage failure, and a non-S3 error is normalized by
/// [AppFailure.from].
AppFailure minioFailure(Object error) {
  if (error is AppFailure) return error;
  if (error is ZfaContextAbortedException) return error.failure;
  if (error is MinioS3Error) {
    final status = error.response?.statusCode;
    final message = error.message ?? '$error';
    switch (status) {
      case 401:
      case 403:
        return AppFailure.unauthenticated(message: message, code: 's3.$status');
      case 404:
        return AppFailure.notFound(message: message, code: 's3.404');
      case 429:
        return AppFailure.rateLimit(message: message, code: 's3.429');
    }
    if (status != null && status >= 500) {
      return AppFailure.storage(message: message, code: 's3.$status');
    }
    return AppFailure.storage(
      message: message,
      code: 's3.${status ?? 'error'}',
    );
  }
  if (error is MinioError) {
    return AppFailure.storage(
      message: error.message ?? '$error',
      code: 'minio',
    );
  }
  return AppFailure.from(error);
}

Future<Result<T, AppFailure>> _guard<T>(
  ZfaContext? context,
  Future<T> Function() operation, {
  void Function(T value)? onAbandon,
}) async {
  try {
    context?.throwIfCancelled();
    final value = await operation();
    try {
      context?.throwIfCancelled();
    } on ZfaContextAbortedException {
      // Cancelled while the operation ran: release the resource it started
      // before reporting the cancellation, so a started poller or byte
      // stream does not outlive the only reference to it.
      onAbandon?.call(value);
      rethrow;
    }
    return Result.ok(value);
  } on ZfaContextAbortedException catch (aborted) {
    return Result.err(aborted.failure);
  } on Object catch (error) {
    return Result.err(minioFailure(error));
  }
}

Future<Result<void, AppFailure>> _guardVoid(
  ZfaContext? context,
  Future<void> Function() operation,
) async {
  try {
    context?.throwIfCancelled();
    await operation();
    context?.throwIfCancelled();
    return const Ok<void, AppFailure>(null);
  } on ZfaContextAbortedException catch (aborted) {
    return Result.err(aborted.failure);
  } on Object catch (error) {
    return Result.err(minioFailure(error));
  }
}

/// Guards a source stream event by event: a value becomes an [Ok], a thrown
/// error one final [Err] instead of escaping the stream.
Stream<Result<T, AppFailure>> _guardStream<T>(
  ZfaContext? context,
  Stream<T> source,
) async* {
  try {
    context?.throwIfCancelled();
    await for (final value in source) {
      context?.throwIfCancelled();
      yield Result.ok(value);
    }
  } on ZfaContextAbortedException catch (aborted) {
    yield Result.err(aborted.failure);
  } on Object catch (error) {
    yield Result.err(minioFailure(error));
  }
}
