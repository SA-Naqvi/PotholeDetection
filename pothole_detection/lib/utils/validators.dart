class AppValidators {
  AppValidators._();

  static const List<String> supportedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> supportedVideoExtensions = ['mp4', 'avi', 'mov', 'mkv'];
  static const int maxImageSizeBytes = 10 * 1024 * 1024;

  static bool isValidImageFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return supportedImageExtensions.contains(ext);
  }

  static bool isValidVideoFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return supportedVideoExtensions.contains(ext);
  }

  static String? validateImageFile(String? path) {
    if (path == null || path.isEmpty) return 'No file selected';
    if (!isValidImageFile(path)) {
      return 'Unsupported file type. Please upload JPG, PNG, or WebP.';
    }
    return null;
  }

  static bool isValidConfidence(double value) => value >= 0.10 && value <= 0.95;
  static bool isValidIou(double value) => value >= 0.20 && value <= 0.80;
  static bool isValidCoordinate(double lat, double lng) =>
      lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
}
