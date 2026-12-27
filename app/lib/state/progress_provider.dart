import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/progress.dart';
import '../data/progress_store.dart';
import '../game/difficulty.dart';
import '../game/level_run.dart';

/// Both are set in main(), after the save has been read.
final progressStoreProvider = Provider<ProgressStore>(
  (ref) => throw UnimplementedError(),
);
final initialProgressProvider = Provider<Progress>(
  (ref) => throw UnimplementedError(),
);

final progressProvider = NotifierProvider<ProgressNotifier, Progress>(
  ProgressNotifier.new,
);

class ProgressNotifier extends Notifier<Progress> {
  Future<void> _writing = Future.value();

  @override
  Progress build() => ref.read(initialProgressProvider);

  void setUp(String name, Difficulty difficulty) => _save(
    state.copyWith(
      playerName: Progress.cleanName(name),
      difficulty: difficulty,
    ),
  );

  void setDifficulty(Difficulty difficulty) =>
      _save(state.copyWith(difficulty: difficulty));

  void completeLevel(String id, Difficulty difficulty, LevelResult result) =>
      _save(
        state.withRecord(
          id,
          LevelRecord(
            stars: result.stars,
            bestTimeMs: result.timeMs,
            hardDone: difficulty == Difficulty.hard,
          ),
        ),
      );

  /// Throws [FormatException] if [text] is not a backup.
  void restore(String text) => _save(state.restore(Progress.fromBackup(text)));

  void _save(Progress progress) {
    state = progress;
    final store = ref.read(progressStoreProvider);
    // One after another, so an older state never overwrites a newer one.
    _writing = _writing.then((_) => store.write(progress.encode())).catchError((
      Object error,
    ) {
      debugPrint('Progress not saved: $error');
    });
  }
}
