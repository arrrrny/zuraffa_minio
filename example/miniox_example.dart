import 'dart:io';

import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';

/// Unwraps a typed result, throwing its failure when it is an error.
T unwrap<T>(Result<T, AppFailure> result) =>
    result.getOrElse(() => throw StateError('${result.errorOrNull}'));

void main() async {
  final minio = unwrap(
    Minio.create(
      endPoint: 'play.min.io',
      accessKey: 'Q3AM3UQ867SPQQA43P2F',
      secretKey: 'zuf+tfteSlswRu7BJ86wekitnifILbZam1KYY3TG',
    ),
  );

  unwrap(
    await minio.fPutObject('testbucket', 'test.png', 'example/custed.png'),
  );

  final stat = unwrap(await minio.statObject('testbucket', 'test.png'));
  assert(stat.size == File('example/custed.png').lengthSync());
}
