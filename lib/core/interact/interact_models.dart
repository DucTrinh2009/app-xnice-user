import '../http/json_parse.dart';
import '../utils/public_key.dart';

enum InteractListMode { viewed, liked }

class InteractListRequestItem {
  const InteractListRequestItem({
    required this.id,
    required this.type,
    required this.viTri,
  });

  final String id;
  final String type;
  final int viTri;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'viTri': viTri,
      };
}

class InteractBranchItem {
  const InteractBranchItem({
    required this.id,
    required this.slug,
    required this.code,
    required this.displayName,
    this.address,
    this.avatarUrl,
    this.imageUrl,
    required this.totalLikeCount,
    required this.totalBookingCount,
    required this.viTri,
  });

  factory InteractBranchItem.fromJson(Map<String, dynamic> json) =>
      InteractBranchItem(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        displayName: jsonStringRequired(json['displayName']),
        address: jsonString(json['address']),
        avatarUrl: jsonString(json['avatarUrl']),
        imageUrl: jsonString(json['imageUrl']),
        totalLikeCount: jsonInt(json['totalLikeCount']),
        totalBookingCount: jsonInt(json['totalBookingCount']),
        viTri: jsonInt(json['viTri'], fallback: 1),
      );

  final String id;
  final String slug;
  final String code;
  final String displayName;
  final String? address;
  final String? avatarUrl;
  final String? imageUrl;
  final int totalLikeCount;
  final int totalBookingCount;
  final int viTri;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

class InteractServiceItem {
  const InteractServiceItem({
    required this.id,
    required this.serviceId,
    required this.serviceSlug,
    required this.serviceCode,
    required this.serviceName,
    this.serviceAvatar,
    this.serviceBanner,
    required this.branchId,
    required this.branchSlug,
    required this.branchCode,
    required this.branchName,
    this.branchAddress,
    required this.durationMinutes,
    required this.basePrice,
    required this.currency,
    required this.totalBookings,
    required this.totalLikes,
    required this.isHot,
    required this.viTri,
  });

  factory InteractServiceItem.fromJson(Map<String, dynamic> json) =>
      InteractServiceItem(
        id: jsonStringRequired(json['id']),
        serviceId: jsonStringRequired(json['serviceId']),
        serviceSlug: jsonStringRequired(json['serviceSlug']),
        serviceCode: jsonStringRequired(json['serviceCode']),
        serviceName: jsonStringRequired(json['serviceName']),
        serviceAvatar: jsonString(json['serviceAvatar']),
        serviceBanner: jsonString(json['serviceBanner']),
        branchId: jsonStringRequired(json['branchId']),
        branchSlug: jsonStringRequired(json['branchSlug']),
        branchCode: jsonStringRequired(json['branchCode']),
        branchName: jsonStringRequired(json['branchName']),
        branchAddress: jsonString(json['branchAddress']),
        durationMinutes: jsonInt(json['durationMinutes']),
        basePrice: jsonInt(json['basePrice']),
        currency: jsonString(json['currency']) ?? 'VND',
        totalBookings: jsonInt(json['totalBookings']),
        totalLikes: jsonInt(json['totalLikes']),
        isHot: jsonBool(json['isHot']),
        viTri: jsonInt(json['viTri'], fallback: 1),
      );

  final String id;
  final String serviceId;
  final String serviceSlug;
  final String serviceCode;
  final String serviceName;
  final String? serviceAvatar;
  final String? serviceBanner;
  final String branchId;
  final String branchSlug;
  final String branchCode;
  final String branchName;
  final String? branchAddress;
  final int durationMinutes;
  final int basePrice;
  final String currency;
  final int totalBookings;
  final int totalLikes;
  final bool isHot;
  final int viTri;

  String get productRouteSlug => encodeServicePublicKey(serviceSlug, serviceCode);
}

sealed class InteractDisplayItem {
  const InteractDisplayItem();
}

class InteractDisplayBranch extends InteractDisplayItem {
  const InteractDisplayBranch(this.item);
  final InteractBranchItem item;
}

class InteractDisplayService extends InteractDisplayItem {
  const InteractDisplayService(this.item);
  final InteractServiceItem item;
}

class InteractListResult {
  const InteractListResult({required this.items});

  factory InteractListResult.fromJson(Map<String, dynamic> json) {
    final rawItems = jsonMapList(json['items']);
    final items = <InteractDisplayItem>[];
    for (final raw in rawItems) {
      final type = jsonString(raw['type']);
      if (type == 'branch') {
        items.add(InteractDisplayBranch(InteractBranchItem.fromJson(raw)));
      } else if (type == 'service') {
        items.add(InteractDisplayService(InteractServiceItem.fromJson(raw)));
      }
    }
    items.sort((a, b) {
      final aPos = switch (a) {
        InteractDisplayBranch(:final item) => item.viTri,
        InteractDisplayService(:final item) => item.viTri,
      };
      final bPos = switch (b) {
        InteractDisplayBranch(:final item) => item.viTri,
        InteractDisplayService(:final item) => item.viTri,
      };
      return aPos.compareTo(bPos);
    });
    return InteractListResult(items: items);
  }

  final List<InteractDisplayItem> items;
}
