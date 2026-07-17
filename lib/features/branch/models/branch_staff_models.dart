import '../../../core/http/json_parse.dart';

class BranchStaffItem {
  const BranchStaffItem({
    required this.id,
    required this.code,
    required this.name,
    this.nickName,
    this.avatar,
    this.roleTitle,
    this.bio,
    this.specialties,
  });

  factory BranchStaffItem.fromJson(Map<String, dynamic> json) => BranchStaffItem(
        id: jsonStringRequired(json['id']),
        code: jsonStringRequired(json['code']),
        name: jsonStringRequired(json['name']),
        nickName: jsonString(json['nickName']),
        avatar: jsonString(json['avatar']),
        roleTitle: jsonString(json['roleTitle']),
        bio: jsonString(json['bio']),
        specialties: jsonString(json['specialties']),
      );

  final String id;
  final String code;
  final String name;
  final String? nickName;
  final String? avatar;
  final String? roleTitle;
  final String? bio;
  final String? specialties;

  String get displayName {
    final nick = nickName?.trim();
    if (nick != null && nick.isNotEmpty) return nick;
    return name;
  }
}
