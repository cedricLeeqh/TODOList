import 'package:flutter/material.dart';

import 'screens/todo_home_screen.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF007AFF),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      useMaterial3: true,
      fontFamily: 'Segoe UI',
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TodoList',
      theme: base.copyWith(
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ),
      ),
      home: const TodoHomeScreen(),
    );
  }
}
