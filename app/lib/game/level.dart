import 'dart:ui';

import 'difficulty.dart';
import 'physics.dart';

/// A level map turned into positions. tools/validate_levels.py checks that
/// levels are playable; this only rejects maps the game cannot build.
class Level {
  Level._({
    required this.id,
    required this.name,
    required this.hint,
    required this.character,
    required this.columns,
  });

  factory Level.fromJson(Map<String, dynamic> json, Difficulty difficulty) {
    final rows = (json['map'] as List<dynamic>).cast<String>();
    if (rows.length * Physics.tile != Physics.levelHeight ||
        rows.any((row) => row.length != rows.first.length)) {
      throw FormatException('Wrong map size in level ${json['id']}');
    }
    final level = Level._(
      id: json['id'] as String,
      name: json['name'] as String,
      hint: json['hint'] as String,
      character: json['character'] as String,
      columns: rows.first.length,
    );
    Offset? start;
    Rect? finish;
    for (final (r, row) in rows.indexed) {
      int? runStart;
      for (var c = 0; c <= row.length; c++) {
        final tile = c < row.length ? row[c] : '';
        final solid = tile.isNotEmpty && difficulty.solidTiles.contains(tile);
        // Neighbouring tiles become one block, so there are no seams.
        if (solid) {
          runStart ??= c;
        } else if (runStart != null) {
          level.solids.add(_tiles(runStart, r, c - runStart));
          runStart = null;
        }
        if (tile.isEmpty || solid) continue;
        if (difficulty.hazardTiles.contains(tile)) {
          level.hazards.add(_tiles(c, r, 1).deflate(Physics.itemInset));
        }
        switch (tile) {
          case 'o':
            level.shells.add(_tiles(c, r, 1).deflate(Physics.itemInset));
          case 'C':
            level.checkpoints.add(_tiles(c, r, 1));
          case 'S':
            start = standingIn(_tiles(c, r, 1));
          case 'F':
            finish = _tiles(c, r, 1);
        }
      }
    }
    if (start == null || finish == null) {
      throw FormatException('No start or finish in level ${json['id']}');
    }
    return level
      ..start = start
      ..finish = finish;
  }

  final String id;
  final String name;

  /// One short sentence that Yumak says.
  final String hint;

  /// Name of the sprite sheet in assets/images.
  final String character;
  final int columns;
  final solids = <Rect>[];
  final hazards = <Rect>[];
  final shells = <Rect>[];
  final checkpoints = <Rect>[];

  /// Top-left corner of the player at the start.
  late final Offset start;
  late final Rect finish;

  double get width => columns * Physics.tile;

  /// Where the player's top-left corner goes to stand in [tile].
  static Offset standingIn(Rect tile) => Offset(
    tile.center.dx - Physics.playerWidth / 2,
    tile.bottom - Physics.playerHeight,
  );

  static Rect _tiles(int column, int row, int width) => Rect.fromLTWH(
    column * Physics.tile,
    row * Physics.tile,
    width * Physics.tile,
    Physics.tile,
  );
}
