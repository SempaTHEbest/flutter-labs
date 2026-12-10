import 'dart:math';

import 'package:flutter/material.dart';

import 'data/auth_repository.dart';
import 'data/database.dart';
import 'data/habit_repository.dart';
import 'data/models.dart';
import 'logic/dates.dart';
import 'screens/auth_gate.dart';
import 'screens/delete_account_screen.dart';
import 'screens/habit_details_screen.dart';
import 'screens/habit_edit_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

const kDemo = bool.fromEnvironment('DEMO');

class DemoStart extends StatelessWidget {
  const DemoStart({super.key});

  Future<Widget> _prepare() async {
    final screen = Uri.base.queryParameters['s'] ?? 'home';
    await AppDatabase.instance.open();
    final auth = AuthRepository.instance;
    if (screen == 'splash') return const SplashScreen(hold: true);
    if (screen == 'login') return const LoginScreen();
    if (screen == 'register') return const RegisterScreen();
    try {
      await auth.login('dmytro@krok.app', 'krok2026!');
    } on AuthException {
      await _seed();
    }
    final user = auth.current.value!;
    final habits = await HabitRepository.instance.habits(user.id);
    return switch (screen) {
      'stats' => HomeScreen(user: user, initialTab: 1),
      'profile' => HomeScreen(user: user, initialTab: 2),
      'details' => HabitDetailsScreen(
        habitId: habits[int.parse(Uri.base.queryParameters['i'] ?? '0')].id!,
      ),
      'new' => HabitEditScreen(userId: user.id),
      'edit' => HabitEditScreen(userId: user.id, habit: habits.first),
      'delete' => DeleteAccountScreen(user: user),
      'gate' => const AuthGate(),
      _ => HomeScreen(user: user),
    };
  }

  static Future<void> _seed() async {
    final user = await AuthRepository.instance.register(
      name: 'Дмитро',
      email: 'dmytro@krok.app',
      password: 'krok2026!',
    );
    final repo = HabitRepository.instance;
    final t = today();
    final start = DateTime(2026, 9, 24);
    final rnd = Random(10);
    final specs = [
      ('Тренування', 1, 2, 12, GoalPeriod.month, 0.3),
      ('Випити 2 л води', 5, 1, 1, GoalPeriod.day, 0.85),
      ('Читання 20 сторінок', 4, 0, 5, GoalPeriod.week, 0.7),
      ('Англійська', 8, 5, 1, GoalPeriod.day, 0.75),
      ('Медитація', 3, 6, 3, GoalPeriod.week, 0.5),
    ];
    for (final (title, icon, color, count, period, p) in specs) {
      final id = await repo.save(
        Habit(
          userId: user.id,
          title: title,
          icon: icon,
          color: habitColors[color].toARGB32(),
          goalCount: count,
          goalPeriod: period,
          createdAt: start,
        ),
      );
      for (var d = start; d.isBefore(t); d = addDays(d, 1)) {
        final r = rnd.nextDouble();
        if (r < p) {
          await repo.setStatus(id, d, EntryStatus.done);
        } else if (r > 0.93) {
          await repo.setStatus(id, d, EntryStatus.missed);
        }
      }
    }
    final hs = await repo.habits(user.id);
    await repo.setStatus(hs[1].id!, t, EntryStatus.done);
    await repo.setStatus(hs[2].id!, t, EntryStatus.done);
    await repo.setStatus(hs[4].id!, t, EntryStatus.missed);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _prepare(),
    builder: (_, s) =>
        s.data ??
        Scaffold(
          backgroundColor: Brand.paper,
          body: Center(child: Text(s.hasError ? '${s.error}' : '')),
        ),
  );
}
