import 'package:flutter/material.dart';
import 'screens/valorant_list_screen.dart';
import 'theme/valorant_theme.dart';

void main() {
  runApp(const ValorantApp());
}

class ValorantApp extends StatelessWidget {
  const ValorantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Valorant Explorer',
      theme: ValorantTheme.darkTheme,
      home: const ValorantListScreen(),
    );
  }
}
