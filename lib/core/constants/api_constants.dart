/// Production API (same as OnNiceApp / onice-web prod).
/// Override: `flutter run --dart-define=API_BASE_URL=https://...`
const kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api2.onnice.net',
);

/// Base URL for media/images from API paths.
const kApiImageBaseUrl = String.fromEnvironment(
  'API_IMAGE_BASE_URL',
  defaultValue: 'https://api2.onnice.net',
);
