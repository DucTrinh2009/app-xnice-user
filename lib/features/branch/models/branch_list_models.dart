import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class BranchServicePreview {
  const BranchServicePreview({
    required this.id,
    required this.name,
    required this.groupName,
    required this.basePrice,
    required this.durationMinutes,
  });

  factory BranchServicePreview.fromJson(Map<String, dynamic> json) =>
      BranchServicePreview(
        id: jsonStringRequired(json['id']),
        name: jsonStringRequired(json['name']),
        groupName: jsonStringRequired(json['groupName']),
        basePrice: jsonInt(json['basePrice']),
        durationMinutes: jsonInt(json['durationMinutes']),
      );

  final String id;
  final String name;
  final String groupName;
  final int basePrice;
  final int durationMinutes;
}

class BranchListItem {
  const BranchListItem({
    required this.id,
    required this.slug,
    required this.code,
    required this.branchUrl,
    required this.name,
    this.address,
    this.avatar,
    this.banner,
    required this.partnerType,
    required this.totalBookingCount,
    required this.totalLikeCount,
    required this.totalViewCount,
    required this.isHeadOffice,
    required this.services,
  });

  factory BranchListItem.fromJson(Map<String, dynamic> json) => BranchListItem(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        branchUrl: jsonStringRequired(json['branchUrl']),
        name: jsonStringRequired(json['name']),
        address: jsonString(json['address']),
        avatar: jsonString(json['avatar']),
        banner: jsonString(json['banner']),
        partnerType: jsonString(json['partnerType']) ?? 'business',
        totalBookingCount: jsonInt(json['totalBookingCount']),
        totalLikeCount: jsonInt(json['totalLikeCount']),
        totalViewCount: jsonInt(json['totalViewCount']),
        isHeadOffice: jsonBool(json['isHeadOffice']),
        services: jsonObjectList(json['services'], BranchServicePreview.fromJson),
      );

  final String id;
  final String slug;
  final String code;
  final String branchUrl;
  final String name;
  final String? address;
  final String? avatar;
  final String? banner;
  final String partnerType;
  final int totalBookingCount;
  final int totalLikeCount;
  final int totalViewCount;
  final bool isHeadOffice;
  final List<BranchServicePreview> services;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

class BranchListResult {
  const BranchListResult({
    required this.items,
    this.pageIndex = 1,
    this.pageCount = 1,
    this.totalRecords = 0,
  });

  final List<BranchListItem> items;
  final int pageIndex;
  final int pageCount;
  final int totalRecords;

  bool get hasMore => pageIndex < pageCount;
}
