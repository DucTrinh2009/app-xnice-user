import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class BranchServiceItem {
  const BranchServiceItem({
    required this.mappingId,
    required this.id,
    this.code,
    this.slug,
    required this.name,
    this.avatar,
    required this.durationMinutes,
    required this.basePrice,
    required this.currency,
    required this.isOnlineBookable,
    required this.groupId,
    required this.groupName,
  });

  factory BranchServiceItem.fromJson(Map<String, dynamic> json) =>
      BranchServiceItem(
        mappingId: jsonStringRequired(json['mappingId']),
        id: jsonStringRequired(json['id']),
        code: jsonString(json['code']),
        slug: jsonString(json['slug']),
        name: jsonStringRequired(json['name']),
        avatar: jsonString(json['avatar']),
        durationMinutes: jsonInt(json['durationMinutes']),
        basePrice: jsonInt(json['basePrice']),
        currency: jsonString(json['currency']) ?? 'VND',
        isOnlineBookable: jsonBool(json['isOnlineBookable'], fallback: true),
        groupId: jsonString(json['groupId']) ?? '',
        groupName: jsonString(json['groupName']) ?? 'Khác',
      );

  final String mappingId;
  final String id;
  final String? code;
  final String? slug;
  final String name;
  final String? avatar;
  final int durationMinutes;
  final int basePrice;
  final String currency;
  final bool isOnlineBookable;
  final String groupId;
  final String groupName;

  String? get productRouteSlug {
    if (slug != null && code != null) {
      return encodeServicePublicKey(slug!, code!);
    }
    return null;
  }
}

class BranchServiceGroup {
  const BranchServiceGroup({
    required this.groupId,
    required this.groupName,
    required this.items,
  });

  final String groupId;
  final String groupName;
  final List<BranchServiceItem> items;
}

class BranchServiceListResult {
  const BranchServiceListResult({
    required this.branchId,
    required this.items,
  });

  final String branchId;
  final List<BranchServiceItem> items;
}

List<BranchServiceGroup> groupBranchServices(List<BranchServiceItem> items) {
  final orderedKeys = <String>[];
  final groups = <String, BranchServiceGroup>{};

  for (final item in items) {
    final key = item.groupId.isNotEmpty ? item.groupId : item.groupName;
    final existing = groups[key];
    if (existing == null) {
      orderedKeys.add(key);
      groups[key] = BranchServiceGroup(
        groupId: item.groupId,
        groupName: item.groupName,
        items: [item],
      );
    } else {
      groups[key] = BranchServiceGroup(
        groupId: existing.groupId,
        groupName: existing.groupName,
        items: [...existing.items, item],
      );
    }
  }

  return orderedKeys.map((key) => groups[key]!).toList();
}
