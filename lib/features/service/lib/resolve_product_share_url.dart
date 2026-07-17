import '../../../core/constants/web_constants.dart';
import '../../../core/utils/public_key.dart';
import '../models/service_info_models.dart';

/// Absolute share URL — prefers `seo.canonicalPath`, no `?branch=` (parity web).
String resolveProductShareUrl({
  String origin = kUserWebBaseUrl,
  required ServiceInfoDetail service,
  ServiceInfoSeo? seo,
}) {
  final base = origin.replaceAll(RegExp(r'/$'), '');
  final canonical = seo?.canonicalPath?.trim();
  if (canonical != null && canonical.isNotEmpty) {
    if (canonical.startsWith('http')) return canonical;
    return '$base${canonical.startsWith('/') ? canonical : '/$canonical'}';
  }

  final slug = service.slug?.trim() ?? '';
  final code = service.code?.trim() ?? '';
  if (slug.isNotEmpty && code.isNotEmpty) {
    return '$base/product/${encodeServicePublicKey(slug, code)}';
  }

  return base;
}
