import 'package:flutter/material.dart';
import 'package:aistorybuddy/screens/home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Story Buddy',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color.fromARGB(255, 248, 245, 255),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6F2BC2),
          secondary: Color(0xff36165e),
          tertiary: Color(0xFF5CCB5F),
          surface: Color(0xfff8f8fb),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          labelMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          labelLarge: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1C1B1F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6F2BC2),
          secondary: Color(0xff36165e),
          tertiary: Color(0xFF5CCB5F),
          surface: Color(0xff2d2d30),
          surfaceContainer: Color(0xFFEDDCFF),
          // surface: Color(0xff1c1b1f),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          labelMedium: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          labelLarge: TextStyle(
            fontFamily: 'plus jakarta sans',
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      home: const MyHomePage(title: 'Story Buddy'),
    );
  }
}
