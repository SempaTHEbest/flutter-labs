import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../logic/dates.dart';
import '../logic/goal.dart';
import 'database.dart';
import 'models.dart';

class HabitWithStats {
  final Habit habit;
  final HabitStats stats;
  final EntryStatus? todayStatus;

  const HabitWithStats(this.habit, this.stats, this.todayStatus);
}

class HabitRepository {
  HabitRepository._();
  static final instance = HabitRepository._();

  final revision = ValueNotifier<int>(0);

  Database get _db => AppDatabase.instance.db;

  void _changed() => revision.value++;

  Future<List<Habit>> habits(int userId) async {
    final rows = await _db.query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id',
    );
    return rows.map(Habit.fromRow).toList();
  }

  Future<Habit?> habit(int id) async {
    final rows = await _db.query('habits', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Habit.fromRow(rows.first);
  }

  Future<int> save(Habit h) async {
    final int id;
    if (h.id == null) {
      id = await _db.insert('habits', h.toRow());
    } else {
      await _db.update('habits', h.toRow(), where: 'id = ?', whereArgs: [h.id]);
      id = h.id!;
    }
    _changed();
    return id;
  }

  Future<void> delete(int habitId) async {
    await _db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
    _changed();
  }

  Future<void> setStatus(int habitId, DateTime day, EntryStatus? status) async {
    final key = dayKey(day);
    if (status == null) {
      await _db.delete(
        'entries',
        where: 'habit_id = ? AND day = ?',
        whereArgs: [habitId, key],
      );
    } else {
      await _db.rawInsert(
        '''
        INSERT INTO entries (habit_id, day, status, updated_at)
        VALUES (?, ?, ?, ?)
        ON CONFLICT (habit_id, day) DO UPDATE
          SET status = excluded.status, updated_at = excluded.updated_at''',
        [habitId, key, status.value, DateTime.now().toIso8601String()],
      );
    }
    _changed();
  }

  Future<List<Entry>> entries(int habitId) async {
    final rows = await _db.query(
      'entries',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'day DESC',
    );
    return rows.map(Entry.fromRow).toList();
  }

  Future<List<HabitWithStats>> overview(int userId) async {
    final list = await habits(userId);
    final rows = await _db.rawQuery(
      '''
      SELECT e.habit_id, e.day, e.status FROM entries e
      JOIN habits h ON h.id = e.habit_id
      WHERE h.user_id = ?''',
      [userId],
    );
    final done = <int, Set<String>>{};
    final todayMap = <int, EntryStatus>{};
    final t = dayKey(today());
    for (final r in rows) {
      final id = r['habit_id'] as int;
      final day = r['day'] as String;
      final status = EntryStatus.parse(r['status'] as int);
      if (status == EntryStatus.done) (done[id] ??= {}).add(day);
      if (day == t) todayMap[id] = status;
    }
    return [
      for (final h in list)
        HabitWithStats(h, HabitStats(h, done[h.id] ?? {}), todayMap[h.id]),
    ];
  }

  Future<({int habits, int entries})> counts(int userId) async {
    final h =
        Sqflite.firstIntValue(
          await _db.rawQuery('SELECT COUNT(*) FROM habits WHERE user_id = ?', [
            userId,
          ]),
        ) ??
        0;
    final e =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            '''
          SELECT COUNT(*) FROM entries e JOIN habits h ON h.id = e.habit_id
          WHERE h.user_id = ?''',
            [userId],
          ),
        ) ??
        0;
    return (habits: h, entries: e);
  }
}
