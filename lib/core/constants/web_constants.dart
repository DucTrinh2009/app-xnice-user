/// Public web app base URL (parity onice-web / user2).
/// Override: `flutter run --dart-define=USER_WEB_BASE_URL=https://...`
const kUserWebBaseUrl = String.fromEnvironment(
  'USER_WEB_BASE_URL',
  defaultValue: 'https://user2.onnice.net',
);
