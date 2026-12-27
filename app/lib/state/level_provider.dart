import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/difficulty.dart';
import '../game/level.dart';
import '../game/level_loader.dart';

final levelProvider = FutureProvider.family<Level, String>(
  (ref, id) => loadLevel(id, Difficulty.medium),
);
