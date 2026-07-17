import 'package:onice_user_app/core/http/api_envelope.dart';
import 'package:onice_user_app/features/branch/models/branch_list_models.dart';
import 'package:test/test.dart';

void main() {
  group('ApiEnvelope.fromJson', () {
    test('parses production branch list envelope with location object', () {
      const sample = {
        'statusCode': 200,
        'isSucceeded': true,
        'location': {
          'lang': 'vi-VN',
          'timeZone': 'UTC+07:00',
          'timeNowUTC': '2026-06-20T00:48:13.855Z',
        },
        'requestId': '093e2200-220c-4c21-b2d9-efcb952f4379',
        'message': 'Thành công',
        'messageCode': 'COMMON.SUCCESS',
        'messageParams': null,
        'resultObj': {
          'items': [
            {
              'id': 'f4ec30db-74bb-4d03-b1e4-e026a37112c9',
              'slug': 'hong-lau-mong',
              'code': 'HLM001',
              'branchUrl': '/hong-lau-mong-HLM001',
              'name': 'Hồng Lâu Mộng',
              'address': '49 Lê Lợi, Quận 1, TP.HCM',
              'avatar': '/avatars/avatar-honglaumong-260515102214-poa09.webp',
              'banner': '/banners/banner-honglaumong-260515102214-g6drk.webp',
              'totalBookingCount': 19,
              'totalLikeCount': 1,
              'totalShareCount': 0,
              'totalReviewCount': 0,
              'totalViewCount': 25,
              'totalServiceCount': 5,
              'totalStaffCount': 3,
              'isHeadOffice': false,
              'partnerType': 'business',
              'services': [],
            },
          ],
        },
        'meta': {
          'pageIndex': 1,
          'pageSize': 1,
          'totalRecords': 5,
          'pageCount': 5,
        },
        'errorCode': null,
        'errors': null,
      };

      final envelope = ApiEnvelope<Map<String, dynamic>>.fromJson(
        sample,
        resultParser: (json) => json as Map<String, dynamic>,
      );

      expect(envelope.isSucceeded, isTrue);
      expect(envelope.location?.lang, 'vi-VN');
      expect(envelope.location?.timeZone, 'UTC+07:00');
      expect(envelope.meta?.totalRecords, 5);

      final items = (envelope.resultObj!['items'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(BranchListItem.fromJson)
          .toList();

      expect(items, hasLength(1));
      expect(items.first.name, 'Hồng Lâu Mộng');
      expect(items.first.shopRouteSlug, 'hong-lau-mong-hlm001');
    });
  });
}
