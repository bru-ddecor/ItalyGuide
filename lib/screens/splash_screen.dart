import 'package:italyguide/controllers/theme_controller.dart';
import 'package:italyguide/screens/home_screen.dart';
import 'package:italyguide/screens/login_screen.dart';
import 'package:italyguide/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  
  @override
  Widget build(BuildContext context) {
     return MultiProvider(providers: [
      ChangeNotifierProvider(create: (context) => ThemeController()),
     ],
    child: Consumer<ThemeController>(builder: (context, themeController, child) {
      return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeController.temaAtual,
      initialRoute: '/',// rota inicial
      routes: {
        '/': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        // 'lugares': (context) => const LugaresScreen(),
      },
    );
    }),
   );      
 }
}
    
    