import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class HomeEventBannerItem {
  const HomeEventBannerItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.ctaLabel,
    this.ctaRoute = '/shop',
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String ctaLabel;
  final String ctaRoute;
}

class HomePostItem {
  const HomePostItem({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.thumbnailUrl,
    required this.postUrl,
  });

  factory HomePostItem.fromJson(Map<String, dynamic> json) => HomePostItem(
    id: jsonStringRequired(json['id']),
    title: jsonStringRequired(json['title']),
    description: jsonString(json['description']) ?? '',
    categoryName: jsonString(json['categoryName']) ?? 'Bài viết',
    thumbnailUrl: jsonString(json['thumbnailUrl']) ?? '',
    postUrl: jsonString(json['postUrl']) ?? '/blog',
  );

  final String id;
  final String title;
  final String description;
  final String categoryName;
  final String thumbnailUrl;
  final String postUrl;
}

class HomeBrandItem {
  const HomeBrandItem({
    required this.id,
    required this.slug,
    required this.code,
    required this.displayName,
    this.address,
    this.avatar,
    this.banner,
    required this.totalBookingCount,
    required this.totalLikeCount,
  });

  factory HomeBrandItem.fromJson(Map<String, dynamic> json) => HomeBrandItem(
    id: jsonStringRequired(json['id']),
    slug: jsonStringRequired(json['slug']),
    code: jsonStringRequired(json['code']),
    displayName: jsonStringRequired(json['displayName']),
    address: jsonString(json['address']),
    avatar: jsonString(json['avatar']),
    banner: jsonString(json['banner']),
    totalBookingCount: jsonInt(json['totalBookingCount']),
    totalLikeCount: jsonInt(json['totalLikeCount']),
  );

  final String id;
  final String slug;
  final String code;
  final String displayName;
  final String? address;
  final String? avatar;
  final String? banner;
  final int totalBookingCount;
  final int totalLikeCount;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

class HomeServiceItem {
  const HomeServiceItem({
    required this.id,
    required this.serviceId,
    required this.serviceSlug,
    required this.serviceCode,
    required this.serviceName,
    this.serviceAvatar,
    this.serviceBanner,
    this.branchAvatar,
    this.branchBanner,
    required this.branchId,
    required this.branchSlug,
    required this.branchCode,
    required this.branchName,
    this.branchAddress,
    required this.durationMinutes,
    required this.basePrice,
    required this.currency,
    required this.totalBookings,
    required this.totalViews,
  });

  factory HomeServiceItem.fromJson(Map<String, dynamic> json) =>
      HomeServiceItem(
        id: jsonStringRequired(json['id']),
        serviceId: jsonStringRequired(json['serviceId']),
        serviceSlug: jsonStringRequired(json['serviceSlug']),
        serviceCode: jsonStringRequired(json['serviceCode']),
        serviceName: jsonStringRequired(json['serviceName']),
        serviceAvatar: jsonString(json['serviceAvatar']),
        serviceBanner: jsonString(json['serviceBanner']),
        branchAvatar: jsonString(json['branchAvatar']),
        branchBanner: jsonString(json['branchBanner']),
        branchId: jsonStringRequired(json['branchId']),
        branchSlug: jsonStringRequired(json['branchSlug']),
        branchCode: jsonStringRequired(json['branchCode']),
        branchName: jsonStringRequired(json['branchName']),
        branchAddress: jsonString(json['branchAddress']),
        durationMinutes: jsonInt(json['durationMinutes']),
        basePrice: jsonInt(json['basePrice']),
        currency: jsonString(json['currency']) ?? 'VND',
        totalBookings: jsonInt(json['totalBookings']),
        totalViews: jsonInt(json['totalViews']),
      );

  final String id;
  final String serviceId;
  final String serviceSlug;
  final String serviceCode;
  final String serviceName;
  final String? serviceAvatar;
  final String? serviceBanner;
  final String? branchAvatar;
  final String? branchBanner;
  final String branchId;
  final String branchSlug;
  final String branchCode;
  final String branchName;
  final String? branchAddress;
  final int durationMinutes;
  final int basePrice;
  final String currency;
  final int totalBookings;
  final int totalViews;

  String get productRouteSlug =>
      encodeServicePublicKey(serviceSlug, serviceCode);
}

class HomeStaffItem {
  const HomeStaffItem({
    required this.id,
    required this.staffId,
    required this.name,
    required this.code,
    this.nickName,
    this.avatar,
    this.roleTitle,
    required this.branchId,
    required this.branchSlug,
    required this.branchCode,
    required this.branchName,
    this.branchAddress,
    this.branchBanner,
  });

  factory HomeStaffItem.fromJson(Map<String, dynamic> json) => HomeStaffItem(
    id: jsonStringRequired(json['id']),
    staffId: jsonStringRequired(json['staffId']),
    name: jsonStringRequired(json['name']),
    code: jsonStringRequired(json['code']),
    nickName: jsonString(json['nickName']),
    avatar: jsonString(json['avatar']),
    roleTitle: jsonString(json['roleTitle']),
    branchId: jsonStringRequired(json['branchId']),
    branchSlug: jsonStringRequired(json['branchSlug']),
    branchCode: jsonStringRequired(json['branchCode']),
    branchName: jsonStringRequired(json['branchName']),
    branchAddress: jsonString(json['branchAddress']),
    branchBanner: jsonString(json['branchBanner']),
  );

  final String id;
  final String staffId;
  final String name;
  final String code;
  final String? nickName;
  final String? avatar;
  final String? roleTitle;
  final String branchId;
  final String branchSlug;
  final String branchCode;
  final String branchName;
  final String? branchAddress;
  final String? branchBanner;

  String get shopAppointmentRoute =>
      '/shop/${encodeBranchPublicKey(branchSlug, branchCode)}';
}
