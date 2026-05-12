import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'screens/shell.dart';
import 'screens/admin/admin_home.dart';

void main() {
  runApp(const PragatiApp());
}

class PragatiApp extends StatelessWidget {
  const PragatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider()..bootstrap(),
      child: MaterialApp(
        title: 'Pragati Path',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _RootGate(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const _HomeByRole(),
        },
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.loading) return const SplashScreen();
    if (!auth.isAuthed) return const LoginScreen();
    return const _HomeByRole();
  }
}

class _HomeByRole extends StatelessWidget {
  const _HomeByRole();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isAdmin) return const AdminHomeScreen();
    return const AppShell();
  }
}
