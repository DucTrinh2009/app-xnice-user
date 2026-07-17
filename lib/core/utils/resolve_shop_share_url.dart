import '../constants/web_constants.dart';
import 'public_key.dart';

/// Absolute share URL for `/shop/{slug}-{code}` (parity web `resolveShopShareUrl`).
String resolveShopShareUrl({
  String origin = kUserWebBaseUrl,
  required String slug,
  required String code,
}) {
  final base = origin.replaceAll(RegExp(r'/$'), '');
  final slugTrim = slug.trim();
  final codeTrim = code.trim();
  if (slugTrim.isEmpty || codeTrim.isEmpty) return base;
  return '$base/shop/${encodeBranchPublicKey(slugTrim, codeTrim)}';
}
