import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class BranchInfoLookup {
  const BranchInfoLookup.bySlugCode({
    required this.slug,
    required this.code,
  }) : id = null;

  const BranchInfoLookup.byId({required this.id})
      : slug = null,
        code = null;

  final String? id;
  final String? slug;
  final String? code;
}

class BranchWorkSchedule {
  const BranchWorkSchedule({
    required this.dayOfWeek,
    required this.isClosed,
    this.openTime,
    this.closeTime,
  });

  factory BranchWorkSchedule.fromJson(Map<String, dynamic> json) =>
      BranchWorkSchedule(
        dayOfWeek: jsonInt(json['dayOfWeek'], fallback: 1),
        isClosed: jsonBool(json['isClosed']),
        openTime: jsonString(json['openTime']),
        closeTime: jsonString(json['closeTime']),
      );

  final int dayOfWeek;
  final bool isClosed;
  final String? openTime;
  final String? closeTime;
}

class BranchDetail {
  const BranchDetail({
    required this.id,
    required this.slug,
    required this.code,
    required this.branchUrl,
    required this.name,
    this.description,
    this.phone,
    this.email,
    this.address,
    this.avatar,
    this.banner,
    required this.images,
    this.latitude,
    this.longitude,
    this.timeZone,
    required this.totalBookingCount,
    required this.totalLikeCount,
    required this.totalReviewCount,
    required this.totalViewCount,
    required this.totalServiceCount,
    required this.totalStaffCount,
    required this.isHeadOffice,
    required this.workSchedules,
  });

  factory BranchDetail.fromJson(Map<String, dynamic> json) => BranchDetail(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        branchUrl: jsonStringRequired(json['branchUrl']),
        name: jsonStringRequired(json['name']),
        description: jsonString(json['description']),
        phone: jsonString(json['phone']),
        email: jsonString(json['email']),
        address: jsonString(json['address']),
        avatar: jsonString(json['avatar']),
        banner: jsonString(json['banner']),
        images: jsonStringList(json['images']),
        latitude: jsonDouble(json['latitude']),
        longitude: jsonDouble(json['longitude']),
        timeZone: jsonString(json['timeZone']),
        totalBookingCount: jsonInt(json['totalBookingCount']),
        totalLikeCount: jsonInt(json['totalLikeCount']),
        totalReviewCount: jsonInt(json['totalReviewCount']),
        totalViewCount: jsonInt(json['totalViewCount']),
        totalServiceCount: jsonInt(json['totalServiceCount']),
        totalStaffCount: jsonInt(json['totalStaffCount']),
        isHeadOffice: jsonBool(json['isHeadOffice']),
        workSchedules:
            jsonObjectList(json['workSchedules'], BranchWorkSchedule.fromJson),
      );

  final String id;
  final String slug;
  final String code;
  final String branchUrl;
  final String name;
  final String? description;
  final String? phone;
  final String? email;
  final String? address;
  final String? avatar;
  final String? banner;
  final List<String> images;
  final double? latitude;
  final double? longitude;
  final String? timeZone;
  final int totalBookingCount;
  final int totalLikeCount;
  final int totalReviewCount;
  final int totalViewCount;
  final int totalServiceCount;
  final int totalStaffCount;
  final bool isHeadOffice;
  final List<BranchWorkSchedule> workSchedules;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

const kWeekdayLabels = [
  '',
  'Chủ nhật',
  'Thứ 2',
  'Thứ 3',
  'Thứ 4',
  'Thứ 5',
  'Thứ 6',
  'Thứ 7',
];

String formatWorkScheduleLine(BranchWorkSchedule schedule) {
  final label = kWeekdayLabels[schedule.dayOfWeek.clamp(1, 7)];
  if (schedule.isClosed) return '$label: Nghỉ';
  final open = schedule.openTime ?? '--:--';
  final close = schedule.closeTime ?? '--:--';
  return '$label: $open – $close';
}
