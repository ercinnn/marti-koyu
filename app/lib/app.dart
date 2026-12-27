import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/rotate_guard.dart';
import 'theme.dart';

class MartiKoyuApp extends StatelessWidget {
  const MartiKoyuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Martı Koyu Tayfası',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: babyBlue),
        fontFamily: 'Roboto',
      ),
      builder: (context, child) => RotateGuard(child: child!),
      home: const HomeScreen(),
    );
  }
}
