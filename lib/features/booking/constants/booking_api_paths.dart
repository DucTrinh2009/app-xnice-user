const kBookingSlotMinutes = 15;
const kBookingLeadMinutes = 15;
const kBlogWebUrl = 'https://user2.onnice.net';
const kPrivacyPolicyUrl = 'https://user2.onnice.net/privacy-policy';
const kTermsServiceUrl = 'https://user2.onnice.net/terms-service';

class BookingApiPaths {
  static const anonymousToken = '/v1/auth/anonymous-token';
  static const bookingWeb = '/v1/branch/booking/web';
  static const bookingInfoForUser = '/v1/booking/info-for-user';
  static String removeBookingByUser(String bookingId) =>
      '/v1/booking/$bookingId/remove-by-user';
  static const customerBookingList = '/v1/customer/booking/list';
  static const customerBookingInfo = '/v1/customer/booking/info';
  static const customerProfile = '/v1/customer/profile';
  static const customerProfilePassword = '/v1/customer/profile/password';
  static const accountCheck = '/v1/account/check';
  static const providerInsert = '/v1/provider/insert';
}
