import 'package:flutter/material.dart';

import '../data/habit_repository.dart';
import '../data/models.dart';
import '../logic/dates.dart';
import '../logic/goal.dart';
import '../theme.dart';
import 'progress_ring.dart';

class HabitTile extends StatelessWidget {
  final HabitWithStats item;
  final VoidCallback onOpen;

  const HabitTile({super.key, required this.item, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final h = item.habit;
    final color = Color(h.color);
    final progress = item.stats.progressAt(today());
    final streak = item.stats.streak();
    final t = Theme.of(context).textTheme;
    final periodWord = switch (h.goalPeriod) {
      GoalPeriod.day => 'сьогодні',
      GoalPeriod.week => 'цього тижня',
      GoalPeriod.month => 'цього місяця',
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              ProgressRing(
                value: progress.ratio,
                color: color,
                size: 48,
                stroke: 4,
                child: Icon(habitIcon(h.icon), color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.title,
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      h.goalPeriod == GoalPeriod.day && h.goalCount == 1
                          ? 'Щодня'
                          : '${progress.done} з ${progress.target} $periodWord',
                      style: t.bodySmall?.copyWith(color: Colors.black54),
                    ),
                    if (streak > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department,
                              size: 16,
                              color: Brand.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Серія: $streak ${periodsWord(h.goalPeriod, streak)}',
                              style: t.labelSmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _CheckButton(item: item),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  final HabitWithStats item;
  const _CheckButton({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = Color(item.habit.color);
    final status = item.todayStatus;
    final repo = HabitRepository.instance;
    final id = item.habit.id!;
    final label = switch (status) {
      EntryStatus.done => 'Виконано сьогодні. Дотик – зняти відмітку',
      EntryStatus.missed => 'Не виконано сьогодні. Дотик – виконано',
      null => 'Відмітити виконання сьогодні',
    };
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
        onLongPress: () => repo.setStatus(id, today(), EntryStatus.missed),
        child: IconButton(
          tooltip: label,
          iconSize: 30,
          onPressed: () => repo.setStatus(
            id,
            today(),
            status == EntryStatus.done ? null : EntryStatus.done,
          ),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: switch (status) {
              EntryStatus.done => Icon(
                Icons.check_circle,
                key: const ValueKey('d'),
                color: color,
              ),
              EntryStatus.missed => const Icon(
                Icons.cancel,
                key: ValueKey('m'),
                color: Brand.missed,
              ),
              null => const Icon(
                Icons.radio_button_unchecked,
                key: ValueKey('n'),
                color: Colors.black38,
              ),
            },
          ),
        ),
      ),
    );
  }
}
