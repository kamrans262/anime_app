abstract final class ScheduleDay {
  static const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static String? normalize(String? input) {
    final value = input?.trim().toLowerCase();
    if (value == null || value.isEmpty) return null;
    for (final day in days) {
      if (value == day.toLowerCase() ||
          value == day.substring(0, 3).toLowerCase()) {
        return day;
      }
    }
    return null;
  }

  /// Schedule times are recurring wall-clock times in the API-supplied timezone.
  /// Do not interpret them as device-local time or invent missing times.
  static String timeLabel(String? time, String? timezone) {
    if (time == null || time.trim().isEmpty) return 'Time to be announced';
    final match = RegExp(r'^([01][0-9]|2[0-3]):([0-5][0-9])(?::[0-5][0-9])?$')
        .firstMatch(time.trim());
    final clock = match == null
        ? time.trim()
        : '${match.group(1)}:${match.group(2)}';
    return timezone == null || timezone.trim().isEmpty
        ? '$clock (timezone not specified)'
        : '$clock · $timezone';
  }
}
