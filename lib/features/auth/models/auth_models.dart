import '../../../core/http/json_parse.dart';
import '../constants/auth_api_paths.dart';

class OtpPayload {
  const OtpPayload({required this.otpId, required this.code});

  factory OtpPayload.fromJson(Map<String, dynamic> json) => OtpPayload(
        otpId: jsonStringRequired(json['otpId']),
        code: jsonStringRequired(json['code']),
      );

  final String otpId;
  final String code;

  Map<String, dynamic> toJson() => {'otpId': otpId, 'code': code};
}

class CustomerAuthUser {
  const CustomerAuthUser({
    required this.id,
    required this.userName,
    required this.accountType,
    this.email,
    this.profileId,
    this.roles = const [],
  });

  factory CustomerAuthUser.fromJson(Map<String, dynamic> json) =>
      CustomerAuthUser(
        id: jsonStringRequired(json['id']),
        userName: jsonStringRequired(json['userName']),
        accountType: jsonString(json['accountType']) ?? 'customer',
        email: jsonString(json['email']),
        profileId: jsonString(json['profileId']),
        roles: jsonList(json['roles']).map((e) => e.toString()).toList(),
      );

  final String id;
  final String userName;
  final String accountType;
  final String? email;
  final String? profileId;
  final List<String> roles;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userName': userName,
        'accountType': accountType,
        if (email != null) 'email': email,
        'profileId': profileId,
        'roles': roles,
      };
}

class CustomerAuthLoginResult {
  const CustomerAuthLoginResult({
    required this.accessToken,
    required this.tokenType,
    required this.expiresInMinutes,
    required this.user,
    this.expiresAt,
    this.cachedAt,
  });

  factory CustomerAuthLoginResult.fromJson(Map<String, dynamic> json) {
    final cachedAtRaw = jsonString(json['cachedAt']);
    final cachedAt =
        cachedAtRaw != null ? DateTime.tryParse(cachedAtRaw) : null;
    final expiresInMinutes = jsonInt(json['expiresInMinutes']);
    final expiresAtRaw = jsonString(json['expiresAt']);
    final expiresAt = expiresAtRaw != null
        ? DateTime.tryParse(expiresAtRaw)
        : cachedAt?.add(Duration(minutes: expiresInMinutes));

    return CustomerAuthLoginResult(
      accessToken: jsonStringRequired(json['accessToken']),
      tokenType: jsonString(json['tokenType']) ?? 'Bearer',
      expiresInMinutes: expiresInMinutes,
      user: CustomerAuthUser.fromJson(requireJsonMap(json['user'], field: 'user')),
      expiresAt: expiresAt,
      cachedAt: cachedAt,
    );
  }

  final String accessToken;
  final String tokenType;
  final int expiresInMinutes;
  final CustomerAuthUser user;
  final DateTime? expiresAt;
  final DateTime? cachedAt;

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  CustomerAuthLoginResult copyWith({
    DateTime? cachedAt,
    DateTime? expiresAt,
  }) {
    final baseCached = cachedAt ?? this.cachedAt ?? DateTime.now();
    return CustomerAuthLoginResult(
      accessToken: accessToken,
      tokenType: tokenType,
      expiresInMinutes: expiresInMinutes,
      user: user,
      cachedAt: baseCached,
      expiresAt:
          expiresAt ?? baseCached.add(Duration(minutes: expiresInMinutes)),
    );
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'tokenType': tokenType,
        'expiresInMinutes': expiresInMinutes,
        'user': user.toJson(),
        'cachedAt': cachedAt?.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
      };
}

typedef CustomerRegisterResult = CustomerAuthLoginResult;

class AnonymousTokenResult {
  const AnonymousTokenResult({
    required this.accessToken,
    required this.expiresInMinutes,
  });

  factory AnonymousTokenResult.fromJson(Map<String, dynamic> json) =>
      AnonymousTokenResult(
        accessToken: jsonStringRequired(json['accessToken']),
        expiresInMinutes: jsonInt(json['expiresInMinutes'], fallback: 60),
      );

  final String accessToken;
  final int expiresInMinutes;

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'expiresInMinutes': expiresInMinutes,
      };
}

class AccountCheckRequest {
  const AccountCheckRequest({
    required this.email,
    this.accountType = 'customer',
  });

  final String email;
  final String accountType;

  Map<String, dynamic> toJson() => {
        'email': email,
        'accountType': accountType,
      };
}

class AccountCheckResult {
  const AccountCheckResult({
    required this.exists,
    this.loginEmail,
  });

  factory AccountCheckResult.fromJson(Map<String, dynamic> json) =>
      AccountCheckResult(
        exists: jsonBool(json['exists']),
        loginEmail: jsonString(json['loginEmail']),
      );

  final bool exists;
  final String? loginEmail;
}

class OtpSendRequest {
  const OtpSendRequest({
    required this.email,
    required this.purpose,
    this.channel = 'email',
  });

  final String email;
  final String purpose;
  final String channel;

  Map<String, dynamic> toJson() => {
        'purpose': mapOtpPurpose(purpose),
        'channel': channel,
        'destination': email,
      };
}

class OtpSendResult {
  const OtpSendResult({
    required this.otpId,
    required this.resendCooldownSeconds,
  });

  factory OtpSendResult.fromJson(Map<String, dynamic> json) => OtpSendResult(
        otpId: jsonStringRequired(json['otpId']),
        resendCooldownSeconds: jsonInt(json['resendCooldownSeconds'], fallback: 60),
      );

  final String otpId;
  final int resendCooldownSeconds;
}

class CustomerRegisterRequest {
  const CustomerRegisterRequest({
    required this.email,
    required this.otp,
  });

  final String email;
  final OtpPayload otp;

  Map<String, dynamic> toJson() => {
        'email': email,
        'otp': otp.toJson(),
      };
}

class CustomerLookupByEmailResult {
  const CustomerLookupByEmailResult({
    required this.found,
    this.customerId,
    this.firstName,
    this.lastName,
    this.phone,
  });

  factory CustomerLookupByEmailResult.fromJson(Map<String, dynamic> json) =>
      CustomerLookupByEmailResult(
        found: jsonBool(json['found']),
        customerId: jsonString(json['customerId']),
        firstName: jsonString(json['firstName']),
        lastName: jsonString(json['lastName']),
        phone: jsonString(json['phone']),
      );

  final bool found;
  final String? customerId;
  final String? firstName;
  final String? lastName;
  final String? phone;
}

class CustomerProfileQuickSetupRequest {
  const CustomerProfileQuickSetupRequest({
    required this.firstName,
    required this.lastName,
    this.phoneCode,
    this.phone,
    this.password,
  });

  final String firstName;
  final String lastName;
  final String? phoneCode;
  final String? phone;
  final String? password;

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        if (phoneCode != null) 'phoneCode': phoneCode,
        if (phone != null) 'phone': phone,
        if (password != null && password!.isNotEmpty) 'password': password,
      };
}
