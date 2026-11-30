import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/session_controller.dart';
import 'screens/home_screen.dart';

import 'package:italyguide/screens/login_screen.dart';
import 'package:italyguide/themes/app_theme.dart';
import 'package:italyguide/controllers/theme_controller.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => SessionController()..restore()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeController>(
      builder: (context, themeController, child) {
        return MaterialApp(
          title: 'Italy Guide',

          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),

          themeMode: themeController.temaAtual,

          // Depois de restaurar a sessão, escolho entre a entrada e a tela inicial.
          home: Consumer<SessionController>(
            builder: (context, session, _) {
              if (session.loading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return session.signedIn
                  ? const HomeScreen()
                  : const LoginScreen();
            },
          ),
        );
      },
    );
  }
}
