import '../../../core/http/json_parse.dart';

class ProvinceListItem {
  const ProvinceListItem({
    required this.id,
    required this.countryId,
    required this.code,
    required this.name,
    required this.slug,
    required this.adminUnitType,
    this.zipCode,
    this.regionLabel,
    this.latitude,
    this.longitude,
    this.isNationalCapital = false,
    this.sortOrder = 0,
  });

  factory ProvinceListItem.fromJson(Map<String, dynamic> json) => ProvinceListItem(
        id: jsonStringRequired(json['id']),
        countryId: jsonStringRequired(json['countryId']),
        code: jsonStringRequired(json['code']),
        name: jsonStringRequired(json['name']),
        slug: jsonStringRequired(json['slug']),
        adminUnitType: jsonStringRequired(json['adminUnitType']),
        zipCode: jsonString(json['zipCode']),
        regionLabel: jsonString(json['regionLabel']),
        latitude: jsonDouble(json['latitude']),
        longitude: jsonDouble(json['longitude']),
        isNationalCapital: jsonBool(json['isNationalCapital']),
        sortOrder: jsonInt(json['sortOrder']),
      );

  final String id;
  final String countryId;
  final String code;
  final String name;
  final String slug;
  final String adminUnitType;
  final String? zipCode;
  final String? regionLabel;
  final double? latitude;
  final double? longitude;
  final bool isNationalCapital;
  final int sortOrder;
}
