import '../../../core/http/json_parse.dart';

class ServiceGroupListItem {
  const ServiceGroupListItem({
    required this.id,
    required this.name,
    required this.slug,
    this.code,
  });

  factory ServiceGroupListItem.fromJson(Map<String, dynamic> json) =>
      ServiceGroupListItem(
        id: jsonStringRequired(json['id']),
        name: jsonStringRequired(json['name']),
        slug: jsonStringRequired(json['slug']),
        code: jsonString(json['code']),
      );

  final String id;
  final String name;
  final String slug;
  final String? code;
}
