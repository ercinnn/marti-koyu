import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/difficulty.dart';
import '../game/level.dart';
import '../game/level_loader.dart';

typedef LevelChoice = ({String id, Difficulty difficulty});

final levelProvider = FutureProvider.family<Level, LevelChoice>(
  (ref, choice) => loadLevel(choice.id, choice.difficulty),
);
