import 'package:flutter/material.dart';
import 'pages/home_screen.dart';

void main() => runApp(const DiaryApp());

class DiaryApp extends StatelessWidget {
  const DiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Diary145',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color.fromARGB(255, 71, 14, 163), // โทนม่วงใกล้เคียงภาพ
        scaffoldBackgroundColor: const Color.fromARGB(255, 234, 230, 239),
      ),
      home: const HomeScreen(),
    );
  }
}
