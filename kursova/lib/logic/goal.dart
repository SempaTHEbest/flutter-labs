import '../data/models.dart';
import 'dates.dart';

({DateTime start, DateTime end}) periodOf(GoalPeriod period, DateTime d) {
  switch (period) {
    case GoalPeriod.day:
      final s = dateOnly(d);
      return (start: s, end: addDays(s, 1));
    case GoalPeriod.week:
      final s = weekStart(d);
      return (start: s, end: addDays(s, 7));
    case GoalPeriod.month:
      final s = monthStart(d);
      return (start: s, end: DateTime(s.year, s.month + 1));
  }
}

class GoalProgress {
  final int done;
  final int target;
  final DateTime start;
  final DateTime end;

  const GoalProgress(this.done, this.target, this.start, this.end);

  double get ratio => target == 0 ? 0 : (done / target).clamp(0, 1).toDouble();
  bool get reached => done >= target;
  int get left => reached ? 0 : target - done;
}

class HabitStats {
  final Habit habit;

  final Set<String> doneDays;

  HabitStats(this.habit, this.doneDays);

  int countIn(DateTime from, DateTime to) {
    var n = 0;
    for (var d = from; d.isBefore(to); d = addDays(d, 1)) {
      if (doneDays.contains(dayKey(d))) n++;
    }
    return n;
  }

  GoalProgress progressAt(DateTime d) {
    final p = periodOf(habit.goalPeriod, d);
    return GoalProgress(
      countIn(p.start, p.end),
      habit.goalCount,
      p.start,
      p.end,
    );
  }

  int streak([DateTime? now]) {
    final t = dateOnly(now ?? DateTime.now());
    var p = periodOf(habit.goalPeriod, t);
    var n = 0;
    if (countIn(p.start, p.end) >= habit.goalCount) n++;
    while (true) {
      p = periodOf(habit.goalPeriod, addDays(p.start, -1));
      if (p.end.isBefore(dateOnly(habit.createdAt)) ||
          p.end == dateOnly(habit.createdAt)) {
        break;
      }
      if (countIn(p.start, p.end) < habit.goalCount) break;
      n++;
    }
    return n;
  }

  int bestDayRun() {
    final days = doneDays.map(DateTime.parse).toList()..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = (prev != null && addDays(prev, 1) == d) ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }
}

String daysWord(int n) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return 'день';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'дні';
  return 'днів';
}

String periodsWord(GoalPeriod p, int n) {
  switch (p) {
    case GoalPeriod.day:
      return daysWord(n);
    case GoalPeriod.week:
      final m10 = n % 10, m100 = n % 100;
      if (m10 == 1 && m100 != 11) return 'тиждень';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'тижні';
      return 'тижнів';
    case GoalPeriod.month:
      final m10 = n % 10, m100 = n % 100;
      if (m10 == 1 && m100 != 11) return 'місяць';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'місяці';
      return 'місяців';
  }
}
