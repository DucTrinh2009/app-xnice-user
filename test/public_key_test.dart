import 'package:onice_user_app/core/utils/public_key.dart';
import 'package:test/test.dart';

void main() {
  group('public key', () {
    test('decodeBranchPublicKey splits at last dash', () {
      final key = tryDecodeBranchPublicKey('hong-lau-mong-hlm001');
      expect(key?.slug, 'hong-lau-mong');
      expect(key?.code, 'hlm001');
    });

    test('decodeServicePublicKey splits at last dash', () {
      final key = tryDecodeServicePublicKey('combo-nail-ngmx5');
      expect(key?.slug, 'combo-nail');
      expect(key?.code, 'ngmx5');
    });

    test('invalid segment returns null', () {
      expect(tryDecodeBranchPublicKey('invalid'), isNull);
      expect(tryDecodeServicePublicKey('-bad-'), isNull);
    });
  });
}
