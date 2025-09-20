import 'package:flutter/material.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/beluga_game.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beluga Echolocation Game',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark, // Ocean theme works better in dark mode
      home: const BelugaGame(),
    );
  }
}
