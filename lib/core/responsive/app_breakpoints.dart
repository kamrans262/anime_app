abstract final class AppBreakpoints {
  static const compact = 360.0;
  static const medium = 600.0;
  static const expanded = 840.0;
  static const large = 1200.0;

  static bool useRail(double width) => width >= medium;

  static int columns(
    double width, {
    double minCardWidth = 140,
    double gap = 12,
  }) {
    assert(minCardWidth > 0 && gap >= 0);
    return ((width + gap) / (minCardWidth + gap)).floor().clamp(1, 7).toInt();
  }
}
