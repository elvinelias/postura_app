import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const PosturaApp());
}

class PosturaApp extends StatelessWidget {
  const PosturaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POSTURA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007AFF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F7), // Light iOS grey
      ),
      home: const DashboardScreen(),
    );
  }
}