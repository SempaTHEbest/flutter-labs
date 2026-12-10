library;

class AppUser {
  final int id;
  final String name;
  final String email;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory AppUser.fromRow(Map<String, Object?> r) => AppUser(
    id: r['id'] as int,
    name: r['name'] as String,
    email: r['email'] as String,
    createdAt: DateTime.parse(r['created_at'] as String),
  );
}

enum GoalPeriod {
  day('day', 'на день'),
  week('week', 'на тиждень'),
  month('month', 'на місяць');

  final String code;
  final String label;
  const GoalPeriod(this.code, this.label);

  static GoalPeriod parse(String code) =>
      values.firstWhere((p) => p.code == code, orElse: () => day);
}

class Habit {
  final int? id;
  final int userId;
  final String title;
  final int icon;
  final int color;
  final int goalCount;
  final GoalPeriod goalPeriod;
  final DateTime createdAt;

  const Habit({
    this.id,
    required this.userId,
    required this.title,
    required this.icon,
    required this.color,
    required this.goalCount,
    required this.goalPeriod,
    required this.createdAt,
  });

  String get goalText => goalPeriod == GoalPeriod.day && goalCount == 1
      ? 'щодня'
      : '$goalCount ${timesWord(goalCount)} ${goalPeriod.label}';

  factory Habit.fromRow(Map<String, Object?> r) => Habit(
    id: r['id'] as int,
    userId: r['user_id'] as int,
    title: r['title'] as String,
    icon: r['icon'] as int,
    color: r['color'] as int,
    goalCount: r['goal_count'] as int,
    goalPeriod: GoalPeriod.parse(r['goal_period'] as String),
    createdAt: DateTime.parse(r['created_at'] as String),
  );

  Map<String, Object?> toRow() => {
    if (id != null) 'id': id,
    'user_id': userId,
    'title': title,
    'icon': icon,
    'color': color,
    'goal_count': goalCount,
    'goal_period': goalPeriod.code,
    'created_at': createdAt.toIso8601String(),
  };

  Habit copyWith({
    String? title,
    int? icon,
    int? color,
    int? goalCount,
    GoalPeriod? goalPeriod,
  }) => Habit(
    id: id,
    userId: userId,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    goalCount: goalCount ?? this.goalCount,
    goalPeriod: goalPeriod ?? this.goalPeriod,
    createdAt: createdAt,
  );
}

enum EntryStatus {
  missed(0),
  done(1);

  final int value;
  const EntryStatus(this.value);
  static EntryStatus parse(int v) => v == 1 ? done : missed;
}

class Entry {
  final int habitId;
  final DateTime day;
  final EntryStatus status;
  final DateTime updatedAt;

  const Entry({
    required this.habitId,
    required this.day,
    required this.status,
    required this.updatedAt,
  });

  factory Entry.fromRow(Map<String, Object?> r) => Entry(
    habitId: r['habit_id'] as int,
    day: DateTime.parse(r['day'] as String),
    status: EntryStatus.parse(r['status'] as int),
    updatedAt: DateTime.parse(r['updated_at'] as String),
  );
}

String timesWord(int n) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return 'раз';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'рази';
  return 'разів';
}
