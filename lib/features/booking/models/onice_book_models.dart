import '../../../core/http/json_parse.dart';

class OniceBookStaff {
  const OniceBookStaff({
    required this.id,
    required this.name,
    this.avatar,
    this.roleTitle,
    this.isUnassigned = false,
  });

  const OniceBookStaff.unassigned()
      : id = '',
        name = 'Không chỉ định',
        avatar = null,
        roleTitle = null,
        isUnassigned = true;

  final String id;
  final String name;
  final String? avatar;
  final String? roleTitle;
  final bool isUnassigned;
}

class OniceBookTimeBook {
  const OniceBookTimeBook({required this.date, required this.hour});

  final String date;
  final String hour;
}

class OniceBookCustomer {
  const OniceBookCustomer({
    this.customerId,
    this.firstName,
    this.lastName,
    this.phone,
    this.phoneCode = '+84',
    this.email,
    this.note,
  });

  final String? customerId;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String phoneCode;
  final String? email;
  final String? note;

  String get fullName {
    final parts =
        [lastName, firstName].whereType<String>().where((s) => s.isNotEmpty);
    return parts.join(' ').trim();
  }
}

class OniceBookBranch {
  const OniceBookBranch({
    required this.id,
    required this.slug,
    required this.code,
    required this.displayName,
    this.address,
    this.timeZone,
  });

  final String id;
  final String slug;
  final String code;
  final String displayName;
  final String? address;
  final String? timeZone;
}

class OniceBookServiceLine {
  const OniceBookServiceLine({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.durationMinutes,
    this.groupName,
  });

  final String id;
  final String name;
  final int price;
  final String currency;
  final int durationMinutes;
  final String? groupName;
}

class OniceBookSession {
  const OniceBookSession({
    this.branch,
    this.services = const [],
    this.staff,
    this.timeBook,
    this.customer,
    this.anonymousAccessToken,
    this.lastBookingId,
    this.lastBookingCode,
  });

  final OniceBookBranch? branch;
  final List<OniceBookServiceLine> services;
  final OniceBookStaff? staff;
  final OniceBookTimeBook? timeBook;
  final OniceBookCustomer? customer;
  final String? anonymousAccessToken;
  final String? lastBookingId;
  final String? lastBookingCode;

  bool get hasBranch => branch != null;
  bool get hasServices => services.isNotEmpty;
  bool get hasStaff => staff != null;
  bool get hasTime => timeBook != null;

  int get totalDurationMinutes =>
      services.fold(0, (sum, s) => sum + s.durationMinutes);

  int get totalPrice => services.fold(0, (sum, s) => sum + s.price);

  OniceBookSession copyWith({
    OniceBookBranch? branch,
    List<OniceBookServiceLine>? services,
    OniceBookStaff? staff,
    bool clearStaff = false,
    OniceBookTimeBook? timeBook,
    bool clearTime = false,
    OniceBookCustomer? customer,
    String? anonymousAccessToken,
    String? lastBookingId,
    String? lastBookingCode,
  }) {
    return OniceBookSession(
      branch: branch ?? this.branch,
      services: services ?? this.services,
      staff: clearStaff ? null : (staff ?? this.staff),
      timeBook: clearTime ? null : (timeBook ?? this.timeBook),
      customer: customer ?? this.customer,
      anonymousAccessToken: anonymousAccessToken ?? this.anonymousAccessToken,
      lastBookingId: lastBookingId ?? this.lastBookingId,
      lastBookingCode: lastBookingCode ?? this.lastBookingCode,
    );
  }
}

class BookingWebResult {
  const BookingWebResult({
    required this.bookingId,
    required this.code,
    required this.status,
    this.scheduledDate,
    this.startTimeLocal,
  });

  factory BookingWebResult.fromJson(Map<String, dynamic> json) => BookingWebResult(
        bookingId: jsonStringRequired(json['bookingId']),
        code: jsonStringRequired(json['code']),
        status: jsonString(json['status']) ?? 'pending_confirmation',
        scheduledDate: jsonString(json['scheduledDate']),
        startTimeLocal: jsonString(json['startTimeLocal']),
      );

  final String bookingId;
  final String code;
  final String status;
  final String? scheduledDate;
  final String? startTimeLocal;
}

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
}

class BookingInfoForUser {
  const BookingInfoForUser({
    required this.bookingId,
    required this.code,
    required this.status,
    required this.statusName,
    required this.branchDisplayName,
    this.branchSlug,
    this.branchCode,
    required this.scheduledDate,
    required this.startTimeLocal,
    this.representativeStaffName,
    required this.serviceLines,
    this.customerNote,
    this.canCancel = false,
  });

  factory BookingInfoForUser.fromJson(Map<String, dynamic> json) {
    final status = jsonString(json['status']) ?? '';
    return BookingInfoForUser(
      bookingId: jsonStringRequired(json['bookingId']),
      code: jsonStringRequired(json['code']),
      status: status,
      statusName: jsonString(json['statusName']) ?? status,
      branchDisplayName: jsonStringRequired(json['branchDisplayName']),
      branchSlug: jsonString(json['branchSlug']),
      branchCode: jsonString(json['branchCode']),
      scheduledDate: jsonStringRequired(json['scheduledDate']),
      startTimeLocal: jsonStringRequired(json['startTimeLocal']),
      representativeStaffName: jsonString(json['representativeStaffName']),
      serviceLines: jsonObjectList(
        json['serviceLines'],
        BookingServiceLineInfo.fromJson,
      ),
      customerNote: jsonString(json['customerNote']),
      canCancel: status == 'pending_confirmation',
    );
  }

  final String bookingId;
  final String code;
  final String status;
  final String statusName;
  final String branchDisplayName;
  final String? branchSlug;
  final String? branchCode;
  final String scheduledDate;
  final String startTimeLocal;
  final String? representativeStaffName;
  final List<BookingServiceLineInfo> serviceLines;
  final String? customerNote;
  final bool canCancel;
}

class BookingServiceLineInfo {
  const BookingServiceLineInfo({
    required this.displayName,
    required this.durationMinutes,
    required this.unitPrice,
    required this.currency,
  });

  factory BookingServiceLineInfo.fromJson(Map<String, dynamic> json) =>
      BookingServiceLineInfo(
        displayName: jsonStringRequired(json['displayName']),
        durationMinutes: jsonInt(json['durationMinutes']),
        unitPrice: jsonInt(json['unitPrice']),
        currency: jsonString(json['currency']) ?? 'VND',
      );

  final String displayName;
  final int durationMinutes;
  final int unitPrice;
  final String currency;
}

class CustomerBookingListItem {
  const CustomerBookingListItem({
    required this.bookingId,
    required this.code,
    required this.status,
    required this.statusName,
    required this.branchDisplayName,
    this.branchAddress,
    this.totalServiceCount = 0,
    this.staffName,
    required this.scheduledDate,
    required this.startTimeLocal,
    required this.source,
  });

  factory CustomerBookingListItem.fromJson(Map<String, dynamic> json) =>
      CustomerBookingListItem(
        bookingId: jsonStringRequired(json['bookingId'] ?? json['id']),
        code: jsonStringRequired(json['code']),
        status: jsonString(json['status']) ?? '',
        statusName: jsonString(json['statusName']) ?? '',
        branchDisplayName:
            jsonString(json['branchDisplayName']) ??
            jsonStringRequired(json['branchName']),
        branchAddress: jsonString(json['branchAddress']),
        totalServiceCount: jsonInt(json['totalServiceCount']),
        staffName: jsonString(json['staffName']),
        scheduledDate: jsonStringRequired(json['scheduledDate']),
        startTimeLocal: jsonStringRequired(json['startTimeLocal']),
        source: jsonString(json['source']) ?? 'online',
      );

  final String bookingId;
  final String code;
  final String status;
  final String statusName;
  final String branchDisplayName;
  final String? branchAddress;
  final int totalServiceCount;
  final String? staffName;
  final String scheduledDate;
  final String startTimeLocal;
  final String source;

  bool get canCancel => source == 'online' && status == 'pending_confirmation';
}

class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.code,
    this.firstName,
    this.lastName,
    this.phone,
    this.phoneCode,
    this.email,
    this.avatar,
    required this.totalBookingCount,
    required this.isPasswordSet,
  });

  factory CustomerProfile.fromJson(Map<String, dynamic> json) => CustomerProfile(
        id: jsonStringRequired(json['id']),
        code: jsonStringRequired(json['code']),
        firstName: jsonString(json['firstName']),
        lastName: jsonString(json['lastName']),
        phone: jsonString(json['phone']),
        phoneCode: jsonString(json['phoneCode']) ?? '+84',
        email: jsonString(json['email']),
        avatar: jsonString(json['avatar']),
        totalBookingCount: jsonInt(json['totalBookingCount']),
        isPasswordSet: jsonBool(json['isPasswordSet']),
      );

  final String id;
  final String code;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? phoneCode;
  final String? email;
  final String? avatar;
  final int totalBookingCount;
  final bool isPasswordSet;

  String get displayName {
    final parts =
        [lastName, firstName].whereType<String>().where((s) => s.isNotEmpty);
    return parts.join(' ').trim().isEmpty ? code : parts.join(' ');
  }
}
