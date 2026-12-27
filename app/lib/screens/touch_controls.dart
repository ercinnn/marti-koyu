import 'package:flutter/material.dart';

import '../game/player_input.dart';
import '../theme.dart';

const _buttonSize = 112.0;
const _gap = 16.0;

/// Left/right pad and jump button. Uses raw pointers, so both thumbs work
/// at the same time and a press counts immediately.
class TouchControls extends StatelessWidget {
  const TouchControls({required this.input, super.key});

  final PlayerInput input;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          MovePad(input: input),
          JumpButton(input: input),
        ],
      ),
    );
  }
}

class MovePad extends StatefulWidget {
  const MovePad({required this.input, super.key});

  final PlayerInput input;

  @override
  State<MovePad> createState() => _MovePadState();
}

class _MovePadState extends State<MovePad> {
  /// Direction per finger; the newest finger wins.
  final _fingers = <int, int>{};

  void _touch(PointerEvent event) {
    // The thumb may slide from one arrow to the other, or off the pad.
    final right = event.localPosition.dx > _buttonSize + _gap / 2;
    _set(() => _fingers[event.pointer] = right ? 1 : -1);
  }

  void _release(PointerEvent event) =>
      _set(() => _fingers.remove(event.pointer));

  void _set(VoidCallback change) {
    final before = _direction;
    change();
    widget.input.touchDirection = _direction;
    if (before != _direction) setState(() {});
  }

  int get _direction => _fingers.isEmpty ? 0 : _fingers.values.last;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _touch,
      onPointerMove: _touch,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Button(
            icon: Icons.arrow_back_rounded,
            label: 'Sol',
            pressed: _direction < 0,
          ),
          const SizedBox(width: _gap),
          _Button(
            icon: Icons.arrow_forward_rounded,
            label: 'Sağ',
            pressed: _direction > 0,
          ),
        ],
      ),
    );
  }
}

class JumpButton extends StatefulWidget {
  const JumpButton({required this.input, super.key});

  final PlayerInput input;

  @override
  State<JumpButton> createState() => _JumpButtonState();
}

class _JumpButtonState extends State<JumpButton> {
  bool _pressed = false;

  void _release(PointerEvent _) => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        widget.input.pressJump();
        setState(() => _pressed = true);
      },
      onPointerUp: _release,
      onPointerCancel: _release,
      child: _Button(
        icon: Icons.arrow_upward_rounded,
        label: 'Zıpla',
        pressed: _pressed,
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.icon,
    required this.label,
    required this.pressed,
  });

  final IconData icon;
  final String label;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _buttonSize,
      height: _buttonSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: pressed ? 0.95 : 0.6),
        border: Border.all(color: deepBlue, width: 3),
      ),
      child: Icon(icon, size: 64, color: deepBlue, semanticLabel: label),
    );
  }
}
