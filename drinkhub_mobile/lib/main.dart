
import 'package:flutter/material.dart';

import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DrinkHubApp());
}

class DrinkHubApp extends StatelessWidget {
  const DrinkHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DrinkHub',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6E9),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF789C32),
          primary: const Color(0xFF789C32),
          secondary: const Color(0xFFA8C94C),
          surface: Colors.white,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F6E9),
          elevation: 0,
        ),
      ),

      home: const SplashPage(),

      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
      },
    );
  }
}
