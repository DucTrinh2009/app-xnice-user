import '../../../core/constants/web_constants.dart';

String buildBookingQrUrl(String bookingCode) {
  final code = bookingCode.trim();
  if (code.isEmpty) return kUserWebBaseUrl;
  return '$kUserWebBaseUrl/booking/qr/$code';
}
