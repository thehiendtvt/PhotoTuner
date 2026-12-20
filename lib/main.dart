import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() => runApp(const PhotoTunerApp());

/// Ứng dụng gốc: theme tối, toàn bộ giao diện tiếng Việt.
class PhotoTunerApp extends StatelessWidget {
  const PhotoTunerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gợi Ý Chỉnh Ảnh',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DB6AC),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101214),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101214),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF1B1E22),
          elevation: 0,
          margin: EdgeInsets.symmetric(vertical: 4),
        ),
      ),
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
