import 'package:flutter/material.dart';

import '../data/habit_repository.dart';
import '../data/models.dart';
import '../logic/dates.dart';
import '../widgets/bars_chart.dart';

class StatsTab extends StatelessWidget {
  final AppUser user;
  const StatsTab({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final repo = HabitRepository.instance;
    return ValueListenableBuilder(
      valueListenable: repo.revision,
      builder: (context, _, _) => FutureBuilder(
        future: repo.overview(user.id),
        builder: (context, snap) {
          final items = snap.data;
          if (items == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _StatsBody(items: items);
        },
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  final List<HabitWithStats> items;
  const _StatsBody({required this.items});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final now = today();

    final days = [for (var i = 6; i >= 0; i--) addDays(now, -i)];
    final perDay = [
      for (final d in days)
        Bar(
          weekdaysShort[d.weekday - 1],
          items.where((i) => i.stats.doneDays.contains(dayKey(d))).length,
        ),
    ];
    final weekTotal = perDay.fold<int>(0, (a, b) => a + b.value);
    final reached = items.where((i) => i.stats.progressAt(now).reached).length;
    final bestRun = items.fold<int>(
      0,
      (a, i) => i.stats.bestDayRun() > a ? i.stats.bestDayRun() : a,
    );

    final month = monthStart(now);
    final monthDays = now.day;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Статистика',
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _Kpi('$weekTotal', 'відміток\nза 7 днів', Icons.check),
            const SizedBox(width: 10),
            _Kpi(
              '$reached/${items.length}',
              'мет досягнуто\nу цьому періоді',
              Icons.flag,
            ),
            const SizedBox(width: 10),
            _Kpi(
              '$bestRun',
              'найдовша\nсерія, днів',
              Icons.local_fire_department,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Виконано за останні 7 днів', style: t.titleMedium),
                const SizedBox(height: 14),
                BarsChart(bars: perDay, color: c.primary),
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
                Text(
                  '${monthsNom[now.month - 1]}: регулярність',
                  style: t.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Частка днів місяця, коли звичку виконано',
                  style: t.bodySmall?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                for (final i in items)
                  _RateRow(
                    item: i,
                    done: i.stats.countIn(month, addDays(now, 1)),
                    days: monthDays,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _Kpi(this.value, this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(label, style: t.labelSmall?.copyWith(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  final HabitWithStats item;
  final int done;
  final int days;
  const _RateRow({required this.item, required this.done, required this.days});

  @override
  Widget build(BuildContext context) {
    final color = Color(item.habit.color);
    final pct = days == 0 ? 0 : (done * 100 / days).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.habit.title)),
              Text(
                '$done/$days · $pct %',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: days == 0 ? 0 : done / days,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}
