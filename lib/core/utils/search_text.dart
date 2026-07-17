const searchKeywordMaxLength = 120;

final _nonLetterNumberSpace = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);
final _multiSpace = RegExp(r'\s+');

/// Matches server `normalizeSearchText` in OnNiceAPI.
String normalizeSearchText(String input, {int maxLength = searchKeywordMaxLength}) {
  var text = input.trim().toLowerCase();
  text = text.replaceAll(_nonLetterNumberSpace, ' ');
  text = text.replaceAll(_multiSpace, ' ').trim();
  if (maxLength > 0 && text.length > maxLength) {
    text = text.substring(0, maxLength).trim();
  }
  return text;
}
