/// Held direction from touch and keyboard, plus pending jump presses.
class PlayerInput {
  int touchDirection = 0;
  int keyDirection = 0;
  bool _jumpPressed = false;

  int get direction => touchDirection != 0 ? touchDirection : keyDirection;

  void pressJump() => _jumpPressed = true;

  bool takeJump() {
    final pressed = _jumpPressed;
    _jumpPressed = false;
    return pressed;
  }

  void clear() {
    touchDirection = 0;
    keyDirection = 0;
    _jumpPressed = false;
  }
}
