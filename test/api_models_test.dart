import 'package:onice_user_app/core/http/api_envelope.dart';
import 'package:onice_user_app/features/auth/models/auth_models.dart';
import 'package:onice_user_app/features/branch/models/branch_detail_models.dart';
import 'package:onice_user_app/features/branch/models/branch_list_models.dart';
import 'package:onice_user_app/features/branch/models/branch_service_list_models.dart';
import 'package:onice_user_app/features/branch/models/branch_staff_models.dart';
import 'package:onice_user_app/features/location/models/province_models.dart';
import 'package:onice_user_app/features/search/models/search_models.dart';
import 'package:onice_user_app/features/service/models/service_info_models.dart';
import 'package:onice_user_app/features/service/models/service_list_models.dart';
import 'package:test/test.dart';

void main() {
  group('ApiEnvelope', () {
    test('parses location object from production envelope', () {
      final envelope = ApiEnvelope<Map<String, dynamic>>.fromJson({
        'statusCode': 200,
        'isSucceeded': true,
        'location': {
          'lang': 'vi-VN',
          'timeZone': 'UTC+07:00',
          'timeNowUTC': '2026-06-20T00:48:13.855Z',
        },
        'requestId': 'test',
        'resultObj': {'items': []},
        'meta': {
          'pageIndex': 1,
          'pageSize': 6,
          'totalRecords': 0,
          'pageCount': 0,
        },
      }, resultParser: (json) => json as Map<String, dynamic>);

      expect(envelope.location?.lang, 'vi-VN');
      expect(envelope.meta?.pageIndex, 1);
    });
  });

  group('BranchListItem', () {
    test('parses production branch item', () {
      final item = BranchListItem.fromJson({
        'id': 'f4ec30db-74bb-4d03-b1e4-e026a37112c9',
        'slug': 'hong-lau-mong',
        'code': 'HLM001',
        'branchUrl': '/hong-lau-mong-HLM001',
        'name': 'Hồng Lâu Mộng',
        'address': '49 Lê Lợi, Quận 1, TP.HCM',
        'avatar': '/avatars/a.webp',
        'banner': '/banners/b.webp',
        'totalBookingCount': 19,
        'totalLikeCount': 1,
        'totalViewCount': 25,
        'isHeadOffice': false,
        'partnerType': 'business',
        'services': [],
      });

      expect(item.shopRouteSlug, 'hong-lau-mong-hlm001');
    });
  });

  group('ProvinceListItem', () {
    test('parses string latitude/longitude from API', () {
      final item = ProvinceListItem.fromJson({
        'id': 'd0b87dbf-4bc0-4f21-9ac8-1a5620cc93f2',
        'countryId': '4158635c-7745-461a-9f39-4d020502847b',
        'code': '01',
        'name': 'Hà Nội',
        'slug': 'ha-noi',
        'adminUnitType': 'province',
        'zipCode': '100000',
        'regionLabel': 'Miền Bắc',
        'latitude': '21.0285',
        'longitude': '105.8542',
        'isNationalCapital': true,
        'sortOrder': 1,
      });

      expect(item.latitude, closeTo(21.0285, 0.0001));
      expect(item.longitude, closeTo(105.8542, 0.0001));
    });
  });

  group('BranchServiceItem', () {
    test('parses branch service with null avatar', () {
      final item = BranchServiceItem.fromJson({
        'mappingId': '91bb7fce-1449-4849-a61d-06e82398c732',
        'id': '433e4191-ff61-4d42-bae3-f113a1d383fa',
        'code': 'NGMX5',
        'slug': 'mong-xinh',
        'name': 'Móng xinh',
        'avatar': null,
        'durationMinutes': 60,
        'basePrice': 150000,
        'currency': 'VND',
        'isOnlineBookable': true,
        'groupId': 'e2000001-0001-4001-8001-000000000001',
        'groupName': 'Dịch vụ móng',
      });

      expect(item.avatar, isNull);
      expect(item.basePrice, 150000);
    });
  });

  group('BranchStaffItem', () {
    test('parses staff with null optional fields', () {
      final item = BranchStaffItem.fromJson({
        'id': 'uuid',
        'code': 'ST001',
        'name': 'Nhân viên A',
        'nickName': 'A',
        'avatar': null,
        'roleTitle': 'Thợ nail',
        'bio': null,
        'specialties': null,
      });

      expect(item.name, 'Nhân viên A');
    });
  });

  group('ServiceListItem', () {
    test('parses production service list item', () {
      final item = ServiceListItem.fromJson({
        'id': '433e4191-ff61-4d42-bae3-f113a1d383fa',
        'mappingId': '91bb7fce-1449-4849-a61d-06e82398c732',
        'code': 'NGMX5',
        'slug': 'mong-xinh',
        'serviceUrl': '/mong-xinh-NGMX5',
        'name': 'Móng xinh',
        'brandName': 'Nguyệt Hoa',
        'brandAddress': '49 Lê Lợi',
        'branchId': '2cb0ed63-064c-4748-a3ca-a89c643cbdf8',
        'branchSlug': 'nguyet-hoa-cac',
        'branchCode': 'NHC002',
        'durationMinutes': 60,
        'basePrice': 150000,
        'currency': 'VND',
        'imageUrl': '/avatars/x.webp',
        'isOnlineBookable': true,
        'serviceGroupName': 'Dịch vụ móng',
        'totalLikes': 3,
        'totalBookings': 12,
        'isHot': true,
      });

      expect(item.productRouteSlug, 'mong-xinh-ngmx5');
      expect(item.totalBookings, 12);
    });
  });

  group('ServiceInfoDetail', () {
    test('parses nested service/group payload', () {
      final detail = ServiceInfoDetail.fromJson({
        'service': {
          'mappingId': '91bb7fce-1449-4849-a61d-06e82398c732',
          'id': '433e4191-ff61-4d42-bae3-f113a1d383fa',
          'code': 'NGMX5',
          'internalCode': 'NGMX5',
          'slug': 'mong-xinh',
          'name': 'Móng xinh',
          'description': 'desc',
          'avatar': '/a.webp',
          'banner': '/b.webp',
          'durationMinutes': 60,
          'basePrice': 150000,
          'currency': 'VND',
          'isOnlineBookable': true,
          'totalLikes': 0,
          'totalViews': 1,
          'totalBookings': 0,
          'totalReviews': 0,
        },
        'group': {
          'id': 'e2000001-0001-4001-8001-000000000001',
          'code': 'NAIL',
          'slug': 'nails',
          'name': 'Dịch vụ móng',
        },
      });

      expect(detail.groupName, 'Dịch vụ móng');
      expect(detail.productRouteSlug, 'mong-xinh-ngmx5');
    });
  });

  group('BranchDetail', () {
    test('parses branch info with work schedules', () {
      final detail = BranchDetail.fromJson({
        'id': 'f4ec30db-74bb-4d03-b1e4-e026a37112c9',
        'slug': 'hong-lau-mong',
        'code': 'HLM001',
        'branchUrl': '/hong-lau-mong-HLM001',
        'name': 'Hồng Lâu Mộng',
        'description': 'desc',
        'phone': '0901231234',
        'email': 'demo@gmail.com',
        'address': '49 Lê Lợi',
        'avatar': '/a.webp',
        'banner': '/b.webp',
        'images': ['/images/1.webp'],
        'latitude': 10.7769,
        'longitude': 106.7009,
        'timeZone': 'UTC+07:00',
        'totalBookingCount': 19,
        'totalLikeCount': 1,
        'totalReviewCount': 0,
        'totalViewCount': 25,
        'totalServiceCount': 5,
        'totalStaffCount': 3,
        'isHeadOffice': false,
        'workSchedules': [
          {
            'dayOfWeek': 1,
            'isClosed': false,
            'openTime': '05:00',
            'closeTime': '22:00',
          },
        ],
      });

      expect(detail.workSchedules, hasLength(1));
      expect(detail.images, ['/images/1.webp']);
    });
  });

  group('SearchSuggestionsResult', () {
    test('parses grouped suggestions', () {
      final result = SearchSuggestionsResult.fromJson({
        'mode': 'prefix',
        'query': 'mong',
        'groups': {
          'branches': {
            'items': [
              {
                'id': '1',
                'keyword': 'hồng lâu mộng',
                'description': 'address',
                'resolutionType': 'direct_entity',
                'targetEntityPath': 'hong-lau-mong-hlm001',
              },
            ],
          },
          'services': {'items': []},
          'freeText': {'items': []},
          'staff': {'items': []},
        },
      });

      expect(result.items, hasLength(1));
      expect(result.items.first.keyword, 'hồng lâu mộng');
    });
  });

  group('CustomerAuthLoginResult', () {
    test('parses login payload with nested user', () {
      final result = CustomerAuthLoginResult.fromJson({
        'accessToken': 'token',
        'tokenType': 'Bearer',
        'expiresInMinutes': 60,
        'user': {
          'id': 'user-id',
          'userName': 'demo@gmail.com',
          'accountType': 'customer',
          'profileId': 'profile-id',
          'roles': ['customer'],
        },
      });

      expect(result.user.profileId, 'profile-id');
      expect(result.accessToken, 'token');
    });
  });
}
