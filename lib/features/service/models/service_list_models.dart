import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class ServiceListFilters {
  const ServiceListFilters({
    this.provinceId,
    this.sortBy = 'views',
    this.minPrice,
    this.maxPrice,
    this.serviceGroupSlug,
  });

  final String? provinceId;
  final String sortBy;
  final int? minPrice;
  final int? maxPrice;
  final String? serviceGroupSlug;

  ServiceListFilters copyWith({
    String? provinceId,
    bool clearProvince = false,
    String? sortBy,
    int? minPrice,
    bool clearMinPrice = false,
    int? maxPrice,
    bool clearMaxPrice = false,
    String? serviceGroupSlug,
    bool clearGroup = false,
  }) {
    return ServiceListFilters(
      provinceId: clearProvince ? null : (provinceId ?? this.provinceId),
      sortBy: sortBy ?? this.sortBy,
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      serviceGroupSlug:
          clearGroup ? null : (serviceGroupSlug ?? this.serviceGroupSlug),
    );
  }

  bool get hasActiveFilters =>
      provinceId != null ||
      sortBy != 'views' ||
      minPrice != null ||
      maxPrice != null;
}

class ServiceListItem {
  const ServiceListItem({
    required this.id,
    required this.mappingId,
    required this.name,
    this.slug,
    this.code,
    required this.serviceUrl,
    required this.brandName,
    this.brandAddress,
    required this.branchId,
    required this.branchSlug,
    required this.branchCode,
    required this.durationMinutes,
    required this.basePrice,
    required this.currency,
    this.imageUrl,
    required this.isOnlineBookable,
    required this.serviceGroupName,
    this.serviceGroupSlug,
    this.totalLikes = 0,
    this.totalBookings = 0,
    this.isHot = false,
  });

  factory ServiceListItem.fromJson(Map<String, dynamic> json) =>
      ServiceListItem(
        id: jsonStringRequired(json['id']),
        mappingId: jsonStringRequired(json['mappingId']),
        name: jsonStringRequired(json['name']),
        slug: jsonString(json['slug']),
        code: jsonString(json['code']),
        serviceUrl: jsonStringRequired(json['serviceUrl']),
        brandName: jsonStringRequired(json['brandName']),
        brandAddress: jsonString(json['brandAddress']),
        branchId: jsonStringRequired(json['branchId']),
        branchSlug: jsonStringRequired(json['branchSlug']),
        branchCode: jsonStringRequired(json['branchCode']),
        durationMinutes: jsonInt(json['durationMinutes']),
        basePrice: jsonInt(json['basePrice']),
        currency: jsonString(json['currency']) ?? 'VND',
        imageUrl: jsonString(json['imageUrl']),
        isOnlineBookable: jsonBool(json['isOnlineBookable'], fallback: true),
        serviceGroupName: jsonStringRequired(json['serviceGroupName']),
        serviceGroupSlug: jsonString(json['serviceGroupSlug']),
        totalLikes: jsonInt(json['totalLikes']),
        totalBookings: jsonInt(json['totalBookings']),
        isHot: jsonBool(json['isHot']),
      );

  final String id;
  final String mappingId;
  final String name;
  final String? slug;
  final String? code;
  final String serviceUrl;
  final String brandName;
  final String? brandAddress;
  final String branchId;
  final String branchSlug;
  final String branchCode;
  final int durationMinutes;
  final int basePrice;
  final String currency;
  final String? imageUrl;
  final bool isOnlineBookable;
  final String serviceGroupName;
  final String? serviceGroupSlug;
  final int totalLikes;
  final int totalBookings;
  final bool isHot;

  String get productRouteSlug {
    if (slug != null && code != null) {
      return encodeServicePublicKey(slug!, code!);
    }
    return serviceUrl;
  }
}

class ServiceListResult {
  const ServiceListResult({
    required this.items,
    this.pageIndex = 1,
    this.pageCount = 1,
    this.totalRecords = 0,
  });

  final List<ServiceListItem> items;
  final int pageIndex;
  final int pageCount;
  final int totalRecords;

  bool get hasMore => pageIndex < pageCount;
}
