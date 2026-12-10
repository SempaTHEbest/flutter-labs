import 'package:flutter/material.dart';

import '../data/models.dart';
import 'habit_edit_screen.dart';
import 'profile_tab.dart';
import 'stats_tab.dart';
import 'today_tab.dart';

class HomeScreen extends StatefulWidget {
  final AppUser user;
  final int initialTab;
  const HomeScreen({super.key, required this.user, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      TodayTab(user: widget.user),
      StatsTab(user: widget.user),
      ProfileTab(user: widget.user),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: tabs),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HabitEditScreen(userId: widget.user.id),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Звичка'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Сьогодні',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Статистика',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профіль',
          ),
        ],
      ),
    );
  }
}
