/// All movement values live here. Units: 64 = one tile, seconds.
/// Changing these changes which gaps and steps a level may contain
/// (now: 3 tiles wide, 2 tiles high).
abstract final class Physics {
  static const tile = 64.0;
  static const levelHeight = 12 * tile;

  static const walkSpeed = 260.0;
  static const jumpSpeed = 800.0;
  static const gravity = 1800.0;
  static const maxFallSpeed = 1200.0;

  /// A jump still works this long after walking off an edge.
  static const coyoteTime = 0.1;

  /// A jump pressed this long before landing is remembered.
  static const jumpBuffer = 0.1;

  static const playerWidth = 44.0;
  static const playerHeight = 60.0;

  /// Shells and hazards are this much smaller than their tile on each side.
  static const itemInset = 12.0;

  static const maxStep = 1 / 120;

  /// A longer frame (e.g. after a stall) is cut to this.
  static const maxFrame = 0.1;
}
