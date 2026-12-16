import 'package:test/test.dart';
import 'package:zuraffa_minio/minio.dart';

void main() {
  group('MinioCancellationToken', () {
    test('cancel completes the token and a second cancel is a no-op', () async {
      final token = MinioCancellationToken();
      expect(token.isCancelled, isFalse);

      token.cancel();
      await token.whenCancelled;
      expect(token.isCancelled, isTrue);

      expect(token.cancel, returnsNormally);
      expect(token.isCancelled, isTrue);
    });
  });
}
