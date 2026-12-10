import 'package:flutter/material.dart';

import '../data/habit_repository.dart';
import '../data/models.dart';
import '../logic/dates.dart';
import '../logic/goal.dart';
import '../theme.dart';
import '../widgets/bars_chart.dart';
import '../widgets/month_calendar.dart';
import '../widgets/progress_ring.dart';
import 'habit_edit_screen.dart';

class HabitDetailsScreen extends StatefulWidget {
  final int habitId;
  const HabitDetailsScreen({super.key, required this.habitId});

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  final _repo = HabitRepository.instance;
  DateTime _month = monthStart(today());

  Future<(Habit, List<Entry>)?> _load() async {
    final h = await _repo.habit(widget.habitId);
    if (h == null) return null;
    return (h, await _repo.entries(widget.habitId));
  }

  void _cycle(DateTime day, EntryStatus? current) {
    final next = switch (current) {
      null => EntryStatus.done,
      EntryStatus.done => EntryStatus.missed,
      EntryStatus.missed => null,
    };
    _repo.setStatus(widget.habitId, day, next);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _repo.revision,
      builder: (context, _, _) => FutureBuilder(
        future: _load(),
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          final (habit, entries) = data;
          return _body(context, habit, entries);
        },
      ),
    );
  }

  Widget _body(BuildContext context, Habit h, List<Entry> entries) {
    final t = Theme.of(context).textTheme;
    final color = Color(h.color);
    final statuses = {for (final e in entries) dayKey(e.day): e.status};
    final stats = HabitStats(h, {
      for (final e in entries)
        if (e.status == EntryStatus.done) dayKey(e.day),
    });
    final now = today();
    final progress = stats.progressAt(now);
    final streak = stats.streak();
    final total = stats.doneDays.length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(habitIcon(h.icon), color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(h.title, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Редагувати',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HabitEditScreen(userId: h.userId, habit: h),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ProgressRing(
                    value: progress.ratio,
                    color: color,
                    size: 92,
                    stroke: 9,
                    child: Text(
                      '${progress.done}/${progress.target}',
                      style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Мета: ${h.goalText}', style: t.titleMedium),
                        const SizedBox(height: 6),
                        Text(
                          progress.reached
                              ? 'Мету на цей період досягнуто!'
                              : _leftText(h, progress),
                          style: t.bodyMedium?.copyWith(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Stat('$streak', 'серія, ${periodsWord(h.goalPeriod, streak)}'),
              const SizedBox(width: 10),
              _Stat('${stats.bestDayRun()}', 'найдовша серія днів'),
              const SizedBox(width: 10),
              _Stat('$total', 'всього виконано'),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Попередній місяць',
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(
                          () =>
                              _month = DateTime(_month.year, _month.month - 1),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${monthsNom[_month.month - 1]} ${_month.year}',
                          textAlign: TextAlign.center,
                          style: t.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Наступний місяць',
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _month == monthStart(now)
                            ? null
                            : () => setState(
                                () => _month = DateTime(
                                  _month.year,
                                  _month.month + 1,
                                ),
                              ),
                      ),
                    ],
                  ),
                  MonthCalendar(
                    month: _month,
                    statuses: statuses,
                    color: color,
                    onTap: (d) => _cycle(d, statuses[dayKey(d)]),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Дотик до дня змінює відмітку',
                    style: t.bodySmall?.copyWith(color: Colors.black45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_chartTitle(h), style: t.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Пунктир – мета',
                    style: t.bodySmall?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  BarsChart(
                    bars: _periodBars(h, stats, now),
                    target: h.goalPeriod == GoalPeriod.day ? 7 : h.goalCount,
                    color: color,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Історія', style: t.titleMedium),
          const SizedBox(height: 6),
          if (entries.isEmpty)
            const Text(
              'Відміток ще немає',
              style: TextStyle(color: Colors.black54),
            ),
          for (final e in entries.take(30)) _HistoryRow(e, color),
        ],
      ),
    );
  }

  String _leftText(Habit h, GoalProgress p) {
    if (h.goalPeriod == GoalPeriod.day) return 'Сьогодні ще не виконано';
    final last = addDays(p.end, -1);
    return 'Залишилось ${p.left} ${timesWord(p.left)} '
        'до ${last.day} ${monthsGen[last.month - 1]}';
  }

  String _chartTitle(Habit h) => h.goalPeriod == GoalPeriod.month
      ? 'Виконано по місяцях'
      : 'Виконано по тижнях';

  List<Bar> _periodBars(Habit h, HabitStats s, DateTime now) {
    final created = dateOnly(h.createdAt);
    bool started(DateTime periodEnd) => periodEnd.isAfter(created);
    if (h.goalPeriod == GoalPeriod.month) {
      return [
        for (var i = 5; i >= 0; i--)
          () {
            final m = DateTime(now.year, now.month - i);
            final p = periodOf(GoalPeriod.month, m);
            if (!started(p.end)) return null;
            return Bar(
              monthsNom[m.month - 1].substring(0, 3),
              s.countIn(p.start, p.end),
            );
          }(),
      ].nonNulls.toList();
    }
    return [
      for (var i = 7; i >= 0; i--)
        () {
          final w = periodOf(GoalPeriod.week, addDays(now, -7 * i));
          if (!started(w.end)) return null;
          return Bar(
            '${w.start.day}.${w.start.month.toString().padLeft(2, '0')}',
            s.countIn(w.start, w.end),
          );
        }(),
    ].nonNulls.toList();
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            children: [
              Text(
                value,
                style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: t.labelSmall?.copyWith(color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final Entry e;
  final Color color;
  const _HistoryRow(this.e, this.color);

  @override
  Widget build(BuildContext context) {
    final done = e.status == EntryStatus.done;
    final u = e.updatedAt;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        done ? Icons.check_circle : Icons.cancel,
        color: done ? color : Brand.missed,
      ),
      title: Text('${shortDate(e.day)}, ${weekdaysFull[e.day.weekday - 1]}'),
      subtitle: Text(done ? 'Виконано' : 'Не виконано'),
      trailing: Text(
        'відмічено ${u.hour.toString().padLeft(2, '0')}:'
        '${u.minute.toString().padLeft(2, '0')}',
        style: const TextStyle(color: Colors.black45, fontSize: 12),
      ),
    );
  }
}
