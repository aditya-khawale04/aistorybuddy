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
        scaffoldBackgroundColor: const Color(0xFFf9f9fc), // surface
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF5600a6),
          onPrimary: Color(0xFFffffff),
          primaryContainer: Color(0xFF6f2bc2),
          onPrimaryContainer: Color(0xFFdabdff),
          secondary: Color(0xFF6e4f98),
          onSecondary: Color(0xFFffffff),
          secondaryContainer: Color(0xFFcfacfd),
          onSecondaryContainer: Color(0xFF5a3c83),
          tertiary: Color(0xFF00490f),
          onTertiary: Color(0xFFffffff),
          tertiaryContainer: Color(0xFF006318),
          onTertiaryContainer: Color(0xFF72e172),
          error: Color(0xFFba1a1a),
          onError: Color(0xFFffffff),
          errorContainer: Color(0xFFffdad6),
          onErrorContainer: Color(0xFF93000a),
          surface: Color(0xFFf9f9fc),
          onSurface: Color(0xFF1a1c1e),
          onSurfaceVariant: Color(0xFF4b4453),
          outline: Color(0xFF7c7485),
          outlineVariant: Color(0xFFcdc3d6),
          inverseSurface: Color(0xFF2f3133),
          onInverseSurface: Color(0xFFf0f0f3),
          inversePrimary: Color(0xFFd8baff),
          surfaceTint: Color(0xFF7938cc),
          surfaceContainerHighest: Color(0xFFe2e2e5),
          surfaceContainerHigh: Color(0xFFe8e8eb),
          surfaceContainer: Color(0xFFedeef1),
          surfaceContainerLow: Color(0xFFf3f3f6),
          surfaceContainerLowest: Color(0xFFffffff),
          surfaceDim: Color(0xFFd9dadd),
          surfaceBright: Color(0xFFf9f9fc),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 48,
            fontWeight: FontWeight.w800,
            height: 56 / 48,
            letterSpacing: -0.96, // 48 * -0.02
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 36 / 28,
          ),
          headlineSmall: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 28 / 22,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 32 / 20,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 28 / 18,
          ),
          labelLarge: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 24 / 16,
            letterSpacing: 0.1,
          ),
          labelMedium: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 20 / 14,
          ),
        ),
      ),
      home: const MyHomePage(title: 'Story Buddy'),
    );
  }
}
