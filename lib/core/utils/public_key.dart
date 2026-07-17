class DecodedBranchPublicKey {
  const DecodedBranchPublicKey({required this.slug, required this.code});

  final String slug;
  final String code;
}

class DecodedServicePublicKey {
  const DecodedServicePublicKey({required this.slug, required this.code});

  final String slug;
  final String code;
}

String encodeBranchPublicKey(String slug, String code) =>
    '$slug-${code.toLowerCase()}';

String encodeServicePublicKey(String slug, String code) =>
    '$slug-${code.toLowerCase()}';

DecodedBranchPublicKey? tryDecodeBranchPublicKey(String segment) {
  final trimmed = segment.trim();
  final last = trimmed.lastIndexOf('-');
  if (last <= 0 || last == trimmed.length - 1) return null;
  return DecodedBranchPublicKey(
    slug: trimmed.substring(0, last),
    code: trimmed.substring(last + 1).toLowerCase(),
  );
}

DecodedServicePublicKey? tryDecodeServicePublicKey(String segment) {
  final trimmed = segment.trim();
  final last = trimmed.lastIndexOf('-');
  if (last <= 0 || last == trimmed.length - 1) return null;
  return DecodedServicePublicKey(
    slug: trimmed.substring(0, last),
    code: trimmed.substring(last + 1).toLowerCase(),
  );
}
