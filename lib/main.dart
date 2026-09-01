import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:italyguide/screens/login_screen.dart';
import 'package:italyguide/themes/app_theme.dart';
import 'package:italyguide/controllers/theme_controller.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeController(),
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

          // SEUS TEMAS CONTINUAM EXATAMENTE OS MESMOS
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),

          // ESSA É A PARTE NOVA:
          themeMode: themeController.temaAtual,

          home: const LoginScreen(),
        );
      },
    );
  }
}