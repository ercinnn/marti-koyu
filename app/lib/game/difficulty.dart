/// Difficulty differences live here. Phase 3 adds the choice and the speeds.
enum Difficulty {
  easy(solidTiles: '#k', hazardTiles: 'x'),
  medium(solidTiles: '#', hazardTiles: 'x'),
  hard(solidTiles: '#', hazardTiles: 'xz');

  const Difficulty({required this.solidTiles, required this.hazardTiles});

  final String solidTiles;
  final String hazardTiles;
}
