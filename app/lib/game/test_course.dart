import 'dart:ui';

import 'physics.dart';

/// Temporary course for tuning the jump on the tablet.
/// Phase 2 replaces it with JSON levels.
abstract final class TestCourse {
  static const width = 64 * Physics.tile;

  static const spawn = Offset(
    Physics.tile,
    11 * Physics.tile - Physics.playerHeight,
  );

  static final solids = [
    // Ground with gaps of 1, 2 and 3 tiles.
    _tiles(0, 11, 12, 1),
    _tiles(13, 11, 8, 1),
    _tiles(23, 11, 9, 1),
    _tiles(35, 11, 29, 1),
    // Steps: 1 tile, then 2 tiles.
    _tiles(40, 10, 1, 1),
    _tiles(41, 9, 3, 2),
    _tiles(48, 9, 2, 2),
    // Floating platforms, each 2 tiles higher.
    _tiles(53, 9, 3, 1),
    _tiles(57, 7, 3, 1),
  ];

  static Rect _tiles(int column, int row, int width, int height) =>
      Rect.fromLTWH(
        column * Physics.tile,
        row * Physics.tile,
        width * Physics.tile,
        height * Physics.tile,
      );
}
