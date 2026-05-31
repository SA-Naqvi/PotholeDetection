class AppConstants {
  AppConstants._();

  static const String appName = 'Pothole Detection';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  static const String dbName = 'pothole_detection.db';
  static const int dbVersion = 1;

  static const String defaultBaseUrl = 'http://localhost:8000';
  static const int inferenceTimeoutSeconds = 30;

  static const double defaultConfidence = 0.25;
  static const double defaultIou = 0.45;
  static const double minConfidence = 0.10;
  static const double maxConfidence = 0.95;
  static const double minIou = 0.20;
  static const double maxIou = 0.80;

  static const int gpsUpdateIntervalSeconds = 2;
  static const int cameraFps = 10;
  static const int historyPageSize = 10;

  static const double defaultLatitude = 33.6844;
  static const double defaultLongitude = 73.0479;
  static const double defaultMapZoom = 13.0;

  static const String prefKeyConfidence = 'defaultConfidence';
  static const String prefKeyIou = 'defaultIou';
  static const String prefKeyMapProvider = 'mapProvider';
  static const String prefKeyBaseUrl = 'baseUrl';
}
