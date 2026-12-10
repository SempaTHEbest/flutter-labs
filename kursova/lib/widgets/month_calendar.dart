import 'package:flutter/material.dart';

import '../data/models.dart';
import '../logic/dates.dart';
import '../theme.dart';

class MonthCalendar extends StatelessWidget {
  final DateTime month;
  final Map<String, EntryStatus> statuses;
  final Color color;
  final DateTime? createdAt;
  final void Function(DateTime day)? onTap;

  const MonthCalendar({
    super.key,
    required this.month,
    required this.statuses,
    required this.color,
    this.createdAt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final first = monthStart(month);
    final lead = first.weekday - 1;
    final n = daysInMonth(month);
    final t = today();
    final cells = <Widget>[
      for (final w in weekdaysShort)
        Center(
          child: Text(
            w,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Colors.black54),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= n; d++)
        _day(context, DateTime(month.year, month.month, d), t),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: cells,
    );
  }

  Widget _day(BuildContext context, DateTime d, DateTime t) {
    final status = statuses[dayKey(d)];
    final future = d.isAfter(t);
    final isToday = d == t;
    final text = '${d.day}';
    Widget inner;
    switch (status) {
      case EntryStatus.done:
        inner = Container(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case EntryStatus.missed:
        inner = Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Brand.missed.withValues(alpha: 0.6)),
          ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.close,
                size: 26,
                color: Brand.missed.withValues(alpha: 0.25),
              ),
              Text(text, style: const TextStyle(color: Brand.missed)),
            ],
          ),
        );
      case null:
        inner = Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: isToday ? Border.all(color: color, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: future ? Colors.black26 : Brand.ink,
              fontWeight: isToday ? FontWeight.w700 : null,
            ),
          ),
        );
    }
    final label =
        '${d.day} ${monthsGen[d.month - 1]}: ${switch (status) {
          EntryStatus.done => 'виконано',
          EntryStatus.missed => 'не виконано',
          null => 'без відмітки',
        }}';
    return Semantics(
      label: label,
      button: !future,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: future || onTap == null ? null : () => onTap!(d),
        child: Padding(padding: const EdgeInsets.all(2), child: inner),
      ),
    );
  }
}
