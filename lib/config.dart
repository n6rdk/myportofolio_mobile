import 'package:flutter/foundation.dart' show kIsWeb;

/// Base URL of the Django REST Framework backend.
///
/// Uses localhost for Flutter Web and the Android emulator host gateway for
/// Android. Override with `--dart-define=API_BASE_URL=<backend-url>` if needed.
const String _defaultApiBaseUrl = kIsWeb
    ? 'http://localhost:8000'
    : 'http://10.0.2.2:8000';

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: _defaultApiBaseUrl,
);
