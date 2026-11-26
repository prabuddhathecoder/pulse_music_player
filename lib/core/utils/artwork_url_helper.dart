/// Helper utilities for transforming iTunes artwork URLs into target resolutions.
class ArtworkUrlHelper {
  ArtworkUrlHelper._();

  static final RegExp _sizePattern = RegExp(r'\d+x\d+bb');

  /// Upscales or resizes an iTunes artwork URL to [size]x[size] pixels.
  static String? resize(String? rawUrl, int size) {
    if (rawUrl == null) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    if (_sizePattern.hasMatch(trimmed)) {
      return trimmed.replaceAll(_sizePattern, '${size}x${size}bb');
    }
    return trimmed;
  }
}
