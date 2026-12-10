import 'package:flutter_test/flutter_test.dart';
import 'package:krok/data/auth_repository.dart';
import 'package:krok/data/models.dart';
import 'package:krok/logic/dates.dart';
import 'package:krok/logic/goal.dart';

Habit habit(GoalPeriod p, int n) => Habit(
  id: 1,
  userId: 1,
  title: 'Тест',
  icon: 0,
  color: 0,
  goalCount: n,
  goalPeriod: p,
  createdAt: DateTime(2026, 9, 1),
);

void main() {
  group('дати', () {
    test('тиждень починається з понеділка', () {
      expect(weekStart(DateTime(2026, 11, 26)), DateTime(2026, 11, 23));
      expect(weekStart(DateTime(2026, 11, 29)), DateTime(2026, 11, 23));
    });
    test('addDays не зсуває дату під час переходу на зимовий час', () {
      expect(addDays(DateTime(2026, 10, 24), 1), DateTime(2026, 10, 25));
      expect(addDays(DateTime(2026, 10, 25), 1), DateTime(2026, 10, 26));
    });
    test('dayKey', () => expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05'));
  });

  group('мета', () {
    test('12 тренувань за місяць', () {
      final days = {for (var d = 1; d <= 9; d++) dayKey(DateTime(2026, 11, d))};
      final s = HabitStats(habit(GoalPeriod.month, 12), days);
      final p = s.progressAt(DateTime(2026, 11, 26));
      expect(p.done, 9);
      expect(p.left, 3);
      expect(p.reached, isFalse);
      expect(p.end, DateTime(2026, 12, 1));
    });

    test('серія щоденної звички не обривається незавершеним днем', () {
      final days = {
        dayKey(DateTime(2026, 11, 23)),
        dayKey(DateTime(2026, 11, 24)),
        dayKey(DateTime(2026, 11, 25)),
      };
      final s = HabitStats(habit(GoalPeriod.day, 1), days);
      expect(s.streak(DateTime(2026, 11, 26)), 3);
      days.add(dayKey(DateTime(2026, 11, 26)));
      expect(s.streak(DateTime(2026, 11, 26)), 4);
    });

    test('серія тижневої мети рахує тижні', () {
      final days = <String>{};
      for (final d in [9, 11, 13, 16, 18, 20]) {
        days.add(dayKey(DateTime(2026, 11, d)));
      }
      final s = HabitStats(habit(GoalPeriod.week, 3), days);
      expect(s.streak(DateTime(2026, 11, 26)), 2);
    });

    test('найдовша серія днів', () {
      final days = {
        for (final d in [1, 2, 3, 5, 6]) dayKey(DateTime(2026, 11, d)),
      };
      expect(HabitStats(habit(GoalPeriod.day, 1), days).bestDayRun(), 3);
    });
  });

  group('слова', () {
    test('рази', () {
      expect(timesWord(1), 'раз');
      expect(timesWord(3), 'рази');
      expect(timesWord(12), 'разів');
      expect(timesWord(21), 'раз');
    });
  });

  group('паролі', () {
    test('однаковий пароль і сіль дають однаковий хеш', () {
      const salt = 'AAAAAAAAAAAAAAAAAAAAAA==';
      expect(
        AuthRepository.hashPassword('secret123', salt),
        AuthRepository.hashPassword('secret123', salt),
      );
      expect(
        AuthRepository.hashPassword('secret123', salt),
        isNot(AuthRepository.hashPassword('secret124', salt)),
      );
    });
    test('перевірки полів', () {
      expect(Validators.email('a@b.ua'), isNull);
      expect(Validators.email('ab.ua'), isNotNull);
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
    });
  });
}
