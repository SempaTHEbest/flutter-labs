import 'package:flutter/material.dart';

import '../data/habit_repository.dart';
import '../data/models.dart';
import '../theme.dart';

class HabitEditScreen extends StatefulWidget {
  final int userId;
  final Habit? habit;
  const HabitEditScreen({super.key, required this.userId, this.habit});

  @override
  State<HabitEditScreen> createState() => _HabitEditScreenState();
}

class _HabitEditScreenState extends State<HabitEditScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.habit?.title);
  late GoalPeriod _period = widget.habit?.goalPeriod ?? GoalPeriod.day;
  late int _count = widget.habit?.goalCount ?? 1;
  late int _icon = widget.habit?.icon ?? 0;
  late int _color = widget.habit?.color ?? habitColors.first.toARGB32();

  bool get _isNew => widget.habit == null;

  int get _maxCount => switch (_period) {
    GoalPeriod.day => 1,
    GoalPeriod.week => 7,
    GoalPeriod.month => 31,
  };

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final base =
        widget.habit ??
        Habit(
          userId: widget.userId,
          title: '',
          icon: 0,
          color: 0,
          goalCount: 1,
          goalPeriod: GoalPeriod.day,
          createdAt: DateTime.now(),
        );
    await HabitRepository.instance.save(
      base.copyWith(
        title: _title.text.trim(),
        icon: _icon,
        color: _color,
        goalCount: _count,
        goalPeriod: _period,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Видалити звичку?'),
        content: const Text('Разом зі звичкою буде видалено всю її історію.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text(
              'Видалити',
              style: TextStyle(color: Brand.missed),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await HabitRepository.instance.delete(widget.habit!.id!);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final color = Color(_color);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Нова звичка' : 'Редагування'),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: 'Видалити звичку',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Вкажіть назву' : null,
              decoration: InputDecoration(
                labelText: 'Назва',
                hintText: 'Наприклад, «Тренування»',
                prefixIcon: Icon(habitIcon(_icon), color: color),
              ),
            ),
            const SizedBox(height: 12),
            Text('Мета', style: t.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<GoalPeriod>(
              segments: const [
                ButtonSegment(value: GoalPeriod.day, label: Text('День')),
                ButtonSegment(value: GoalPeriod.week, label: Text('Тиждень')),
                ButtonSegment(value: GoalPeriod.month, label: Text('Місяць')),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() {
                _period = s.first;
                _count = _count.clamp(1, _maxCount);
                if (_period == GoalPeriod.month && _count < 4) _count = 12;
                if (_period == GoalPeriod.week && _count < 2) _count = 3;
              }),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Менше',
                      onPressed: _count > 1
                          ? () => setState(() => _count--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Expanded(
                      child: Text(
                        _period == GoalPeriod.day
                            ? 'Щодня'
                            : '$_count ${timesWord(_count)} ${_period.label}',
                        textAlign: TextAlign.center,
                        style: t.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Більше',
                      onPressed: _count < _maxCount
                          ? () => setState(() => _count++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Значок', style: t.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, icon) in habitIcons.indexed)
                  _Choice(
                    selected: i == _icon,
                    color: color,
                    onTap: () => setState(() => _icon = i),
                    child: Icon(
                      icon,
                      color: i == _icon ? Colors.white : Colors.black54,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Колір', style: t.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in habitColors)
                  Semantics(
                    label: 'Колір',
                    selected: c.toARGB32() == _color,
                    child: GestureDetector(
                      onTap: () => setState(() => _color = c.toARGB32()),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: c,
                        child: c.toARGB32() == _color
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _save,
              child: Text(_isNew ? 'Додати звичку' : 'Зберегти'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  const _Choice({
    required this.selected,
    required this.color,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selected ? color : const Color(0xFFE4E1D8)),
      ),
      child: child,
    ),
  );
}
