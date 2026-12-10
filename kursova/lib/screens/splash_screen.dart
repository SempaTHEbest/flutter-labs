import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/database.dart';
import '../theme.dart';
import '../widgets/brand_mark.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  final bool hold;
  const SplashScreen({super.key, this.hold = false});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    if (!widget.hold) _start();
  }

  Future<void> _start() async {
    final minDelay = Future.delayed(const Duration(milliseconds: 1400));
    await AppDatabase.instance.open();
    await AuthRepository.instance.restoreSession();
    await minDelay;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const AuthGate(),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
    return Scaffold(
      backgroundColor: Brand.teal,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween(begin: 0.6, end: 1.0).animate(scale),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 24),
                  ],
                ),
                child: const BrandMark(size: 128),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: _anim,
              child: Column(
                children: [
                  Text(
                    'Крок',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Маленькі кроки щодня',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
