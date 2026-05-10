import 'package:aplikasi_liriklagu/Screens/main_screen.dart';
import 'package:aplikasi_liriklagu/Screens/profile_screen.dart';
import 'package:aplikasi_liriklagu/Screens/sign_in.dart';
import 'package:aplikasi_liriklagu/Screens/sign_up.dart';
import 'package:aplikasi_liriklagu/Screens/splash_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Lirik Lagu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/signin': (context) => const SignInScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainScreen(),
        '/profilescreen': (context) => const ProfileScreen(),
      },
    );
  }
}
