import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/character_art.dart';
import '../game/difficulty.dart';
import '../game/level.dart';
import '../game/level_loader.dart';

typedef LevelChoice = ({String id, Difficulty difficulty});

final levelProvider = FutureProvider.family<Level, LevelChoice>(
  (ref, choice) => loadLevel(choice.id, choice.difficulty),
);

final characterArtProvider = FutureProvider.family<CharacterArt, String>(
  (ref, name) => loadCharacterArt(name),
);

typedef Stage = ({Level level, CharacterArt art});

/// A level together with the drawings it needs.
final stageProvider = FutureProvider.family<Stage, LevelChoice>((
  ref,
  choice,
) async {
  final level = await ref.watch(levelProvider(choice).future);
  final art = await ref.watch(characterArtProvider(level.character).future);
  return (level: level, art: art);
});
