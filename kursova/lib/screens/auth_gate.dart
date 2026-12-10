import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/models.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: AuthRepository.instance.current,
      builder: (_, user, _) =>
          user == null ? const LoginScreen() : HomeScreen(user: user),
    );
  }
}
