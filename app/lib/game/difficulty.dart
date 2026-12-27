/// All difficulty differences live here. The player's own speed and jump are
/// the same everywhere, so what she learned keeps working.
enum Difficulty {
  easy(label: 'Kolay', solidTiles: '#k', hazardTiles: 'x', hintAfterFalls: 2),
  medium(label: 'Orta', solidTiles: '#', hazardTiles: 'x', hintAfterFalls: 4),
  hard(label: 'Zor', solidTiles: '#', hazardTiles: 'xz', hintAfterFalls: null);

  const Difficulty({
    required this.label,
    required this.solidTiles,
    required this.hazardTiles,
    required this.hintAfterFalls,
  });

  /// Falls in one place before Yumak offers the easy setting.
  static const offerEasyAfterFalls = 5;

  final String label;
  final String solidTiles;
  final String hazardTiles;

  /// Falls in one place before Yumak gives a hint; null: only when tapped.
  final int? hintAfterFalls;
}
