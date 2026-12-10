import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/models.dart';
import '../logic/dates.dart';
import '../theme.dart';
import 'delete_account_screen.dart';

class ProfileTab extends StatelessWidget {
  final AppUser user;
  const ProfileTab({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Профіль',
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: Brand.teal,
            child: Text(
              user.name.characters.first.toUpperCase(),
              style: t.headlineLarge?.copyWith(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(user.name, style: t.titleLarge, textAlign: TextAlign.center),
        Text(
          user.email,
          style: t.bodyMedium?.copyWith(color: Colors.black54),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'З нами з ${shortDate(user.createdAt)}',
          style: t.bodySmall?.copyWith(color: Colors.black45),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Вийти'),
                subtitle: const Text('Дані залишаться на пристрої'),
                onTap: () => AuthRepository.instance.logout(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Brand.missed),
                title: const Text(
                  'Видалити обліковий запис',
                  style: TextStyle(color: Brand.missed),
                ),
                subtitle: const Text('Разом з усіма звичками та історією'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DeleteAccountScreen(user: user),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Про застосунок'),
            subtitle: const Text(
              'Крок 1.0 · дані зберігаються в SQLite '
              'на цьому пристрої',
            ),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Крок',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Курсова робота, ЛНТУ, 2026',
            ),
          ),
        ),
      ],
    );
  }
}
