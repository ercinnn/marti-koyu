import 'package:flutter/material.dart';

import '../theme.dart';

class ShellCounter extends StatelessWidget {
  const ShellCounter({required this.count, required this.total, super.key});

  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Deniz kabuğu',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFB3D1),
              border: Border.all(color: deepBlue, width: 3),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count / $total',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: deepBlue,
            ),
          ),
        ],
      ),
    );
  }
}
