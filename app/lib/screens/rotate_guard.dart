import 'package:flutter/material.dart';

import '../theme.dart';

/// Covers the whole app while the tablet is held upright.
class RotateGuard extends StatelessWidget {
  const RotateGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Always at the same position, so the game keeps its state.
        ExcludeSemantics(excluding: portrait, child: child),
        if (portrait)
          const Material(
            color: babyBlue,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.screen_rotation, size: 120, color: deepBlue),
                  SizedBox(height: 32),
                  Text(
                    'Tableti yan çevir',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      color: deepBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
