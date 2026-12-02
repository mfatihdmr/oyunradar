import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/notifications/release_reminders.dart';

void main() {
  group('reminderFireTime', () {
    final now = DateTime(2026, 12, 2, 9, 30);

    test('fires at 10:00 on a future release day', () {
      final fire = reminderFireTime('2026-12-10', now);
      expect(fire, DateTime(2026, 12, 10, 10));
    });

    test('fires later today when release is today before 10:00', () {
      final fire = reminderFireTime('2026-12-02', now);
      expect(fire, DateTime(2026, 12, 2, 10));
    });

    test('moves to tomorrow when the 10:00 slot already passed', () {
      final later = DateTime(2026, 12, 2, 15, 0);
      final fire = reminderFireTime('2026-12-02', later);
      expect(fire, DateTime(2026, 12, 3, 10));
    });

    test('ignores past release dates', () {
      expect(reminderFireTime('2020-01-01', now), isNull);
      expect(reminderFireTime('2026-12-01', now), isNull);
    });

    test('ignores missing or malformed dates', () {
      expect(reminderFireTime(null, now), isNull);
      expect(reminderFireTime('', now), isNull);
      expect(reminderFireTime('TBA', now), isNull);
    });
  });

  group('reminderId', () {
    test('is stable and positive', () {
      expect(reminderId('the-witcher-3'), reminderId('the-witcher-3'));
      expect(reminderId('the-witcher-3'), greaterThanOrEqualTo(0));
      expect(reminderId('the-witcher-3'), lessThan(0x40000000));
    });

    test('distinguishes different slugs', () {
      expect(reminderId('game-a'), isNot(reminderId('game-b')));
    });
  });
}
