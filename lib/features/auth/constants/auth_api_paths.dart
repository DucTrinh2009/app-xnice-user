class AuthApiPaths {
  static const anonymousToken = '/v1/auth/anonymous-token';
  static const otpSend = '/v1/otp/send';
  static const accountCheck = '/v1/account/check';
  static const loginPassword = '/v1/customer/auth/login';
  static const loginOtp = '/v1/customer/auth/login/otp';
  static const lookupByEmail = '/v1/customer/lookup-by-email';
  static const register = '/v1/customer/register';
  static const profileQuickSetup = '/v1/customer/profile/quick-setup';
}

const defaultCustomerPhoneCountryCode = '+84';

String mapOtpPurpose(String purpose) {
  switch (purpose) {
    case 'register':
      return 'account_register';
    case 'login':
      return 'login';
    default:
      return purpose;
  }
}
