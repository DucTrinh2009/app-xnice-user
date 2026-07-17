import 'package:test/test.dart';
import 'package:onice_user_app/core/utils/search_text.dart';

void main() {
  group('normalizeSearchText', () {
    test('lowercases text', () {
      expect(normalizeSearchText('HELLO World'), 'hello world');
    });

    test('keeps Vietnamese diacritics', () {
      expect(normalizeSearchText('Chăm sóc tóc'), 'chăm sóc tóc');
    });

    test('removes special characters', () {
      expect(normalizeSearchText('Spa @ Demo #1!!!'), 'spa demo 1');
    });

    test('collapses multiple spaces', () {
      expect(normalizeSearchText('  gel---nail  '), 'gel nail');
    });
  });
}
