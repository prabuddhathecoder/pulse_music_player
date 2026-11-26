/// Formats [Duration] values into user-facing strings like `0:15`.
class DurationFormatter {
  DurationFormatter._();

  /// Formats [duration] as `m:ss` (e.g., `0:15`, `0:30`, `3:04`).
  static String format(Duration duration) {
    final safeSeconds = duration.inSeconds.clamp(0, 359999);
    final minutes = safeSeconds ~/ 60;
    final seconds = safeSeconds % 60;
    final paddedSeconds = seconds.toString().padLeft(2, '0');
    return '$minutes:$paddedSeconds';
  }
}
