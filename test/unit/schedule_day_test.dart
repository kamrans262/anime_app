import 'package:anime_app/features/schedule/domain/schedule_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'recurring schedule uses source timezone and does not invent missing times',
    () {
      expect(ScheduleDay.normalize('monday'), 'Monday');
      expect(ScheduleDay.normalize('Fri'), 'Friday');
      expect(ScheduleDay.normalize('unknown'), isNull);
      expect(
        ScheduleDay.timeLabel('10:30:00', 'Asia/Shanghai'),
        '10:30 · Asia/Shanghai',
      );
      expect(
        ScheduleDay.timeLabel(null, 'Asia/Shanghai'),
        'Time to be announced',
      );
      expect(
        ScheduleDay.timeLabel('08:00', null),
        '08:00 (timezone not specified)',
      );
    },
  );
}
