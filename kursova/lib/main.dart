import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'demo.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KrokApp());
}

class KrokApp extends StatelessWidget {
  const KrokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Крок',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('uk'),
      supportedLocales: const [Locale('uk')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: kDemo ? const DemoStart() : const SplashScreen(),
    );
  }
}
