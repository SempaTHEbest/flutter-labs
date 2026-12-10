import 'package:flutter/material.dart';

import '../data/habit_repository.dart';
import '../data/models.dart';
import '../logic/dates.dart';
import '../widgets/habit_tile.dart';
import 'habit_details_screen.dart';

class TodayTab extends StatelessWidget {
  final AppUser user;
  const TodayTab({super.key, required this.user});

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
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              _Header(user: user, items: items),
              const SizedBox(height: 16),
              if (items.isEmpty) const _Empty(),
              for (final it in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HabitTile(
                    item: it,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            HabitDetailsScreen(habitId: it.habit.id!),
                      ),
                    ),
                  ),
                ),
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Дотик до кола – виконано, утримання – не виконано',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Colors.black45),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppUser user;
  final List<HabitWithStats> items;
  const _Header({required this.user, required this.items});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final done = items.where((i) => i.todayStatus == EntryStatus.done).length;
    final total = items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          longDate(today()),
          style: t.labelLarge?.copyWith(color: Colors.black54),
        ),
        Text(
          'Привіт, ${user.name}!',
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (total > 0) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done == total
                      ? 'Усе виконано – чудовий день!'
                      : 'Виконано $done з $total',
                  style: t.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    color: c.secondary,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 60),
    child: Column(
      children: [
        const Icon(Icons.flag_outlined, size: 64, color: Colors.black26),
        const SizedBox(height: 12),
        Text(
          'Ще немає жодної звички',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(
          'Натисніть «Звичка», щоб додати першу',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    ),
  );
}
