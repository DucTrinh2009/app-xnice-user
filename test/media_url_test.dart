import 'package:onice_user_app/core/utils/media_url.dart';
import 'package:test/test.dart';

void main() {
  test('resolveMediaUrl returns null for empty', () {
    expect(resolveMediaUrl(null), isNull);
    expect(resolveMediaUrl(''), isNull);
  });

  test('resolveMediaUrl keeps absolute URLs', () {
    expect(
      resolveMediaUrl('https://cdn.example.com/a.png'),
      'https://cdn.example.com/a.png',
    );
  });

  test('resolveMediaUrl prefixes relative paths', () {
    expect(
      resolveMediaUrl('/media/avatar.png'),
      'https://api2.onnice.net/media/avatar.png',
    );
  });
}
