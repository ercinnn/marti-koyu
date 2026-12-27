import 'package:flutter/material.dart';

import '../theme.dart';

/// Top-left button of a [Stack]; returns to the home screen.
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      top: 16,
      child: IconButton(
        tooltip: 'Ana ekran',
        iconSize: 48,
        constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
        color: deepBlue,
        icon: const Icon(Icons.home_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
