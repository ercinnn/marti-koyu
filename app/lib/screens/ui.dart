import 'package:flutter/material.dart';

import '../game/difficulty.dart';
import '../theme.dart';

/// Shared building blocks, sized for small hands.

const titleStyle = TextStyle(
  fontSize: 44,
  fontWeight: FontWeight.bold,
  color: deepBlue,
);
const bodyStyle = TextStyle(fontSize: 26, color: deepBlue);

class BigButton extends StatelessWidget {
  const BigButton(
    this.label, {
    required this.onPressed,
    this.primary = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    // merge() keeps the values of the style it is called on.
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(200, 76)),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Roboto',
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      side: primary
          ? null
          : const WidgetStatePropertyAll(BorderSide(color: deepBlue, width: 3)),
    );
    return primary
        ? FilledButton(
            style: style.merge(
              FilledButton.styleFrom(
                backgroundColor: deepBlue,
                foregroundColor: Colors.white,
              ),
            ),
            onPressed: onPressed,
            child: Text(label),
          )
        : OutlinedButton(
            style: style.merge(
              OutlinedButton.styleFrom(foregroundColor: deepBlue),
            ),
            onPressed: onPressed,
            child: Text(label),
          );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      iconSize: 48,
      constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
      color: deepBlue,
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}

/// Dims what is behind it and shows a white card in the middle.
class PanelOverlay extends StatelessWidget {
  const PanelOverlay({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: deepBlue.withValues(alpha: 0.5),
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      ),
    );
  }
}

class StarIcon extends StatelessWidget {
  const StarIcon({required this.earned, required this.size, super.key});

  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    earned ? Icons.star_rounded : Icons.star_border_rounded,
    size: size,
    color: earned ? gold : deepBlue,
    semanticLabel: earned ? 'Yıldız' : 'Boş yıldız',
  );
}

class DifficultyPicker extends StatelessWidget {
  const DifficultyPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Difficulty selected;
  final ValueChanged<Difficulty> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        for (final difficulty in Difficulty.values)
          Semantics(
            selected: difficulty == selected,
            child: BigButton(
              difficulty.label,
              primary: difficulty == selected,
              onPressed: () => onChanged(difficulty),
            ),
          ),
      ],
    );
  }
}
