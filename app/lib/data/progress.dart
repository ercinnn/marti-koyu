import 'dart:convert';
import 'dart:math';

import '../game/difficulty.dart';

/// Best results of one level. Stars: finished, all shells, no falls.
class LevelRecord {
  const LevelRecord({
    this.stars = const [false, false, false],
    this.bestTimeMs,
    this.hardDone = false,
  });

  /// Anything missing or of the wrong type counts as "not earned".
  factory LevelRecord.fromJson(Map<String, dynamic> json) {
    final stars = json['stars'];
    final time = json['best_time_ms'];
    return LevelRecord(
      stars: [
        for (var i = 0; i < 3; i++)
          stars is List && i < stars.length && stars[i] == true,
      ],
      bestTimeMs: time is int && time > 0 ? time : null,
      hardDone: json['hard_done'] == true,
    );
  }

  final List<bool> stars;
  final int? bestTimeMs;
  final bool hardDone;

  bool get finished => stars[0];
  int get starCount => stars.where((star) => star).length;

  /// Earned stars are never lost, whichever side they come from.
  LevelRecord merge(LevelRecord other) {
    final times = [?bestTimeMs, ?other.bestTimeMs];
    return LevelRecord(
      stars: [for (var i = 0; i < 3; i++) stars[i] || other.stars[i]],
      bestTimeMs: times.isEmpty ? null : times.reduce(min),
      hardDone: hardDone || other.hardDone,
    );
  }

  Map<String, dynamic> toJson() => {
    'stars': stars,
    'best_time_ms': bestTimeMs,
    'hard_done': hardDone,
  };
}

/// Everything that is saved on the tablet.
class Progress {
  const Progress({
    this.playerName = '',
    this.levels = const {},
    this.difficulty = Difficulty.medium,
    this.music = true,
    this.sfx = true,
  });

  /// Reads whatever is usable and falls back to defaults for the rest.
  factory Progress.fromJson(Map<String, dynamic> json) {
    final name = json['player_name'];
    final levels = json['levels'];
    final settings = json['settings'];
    final options = settings is Map<String, dynamic>
        ? settings
        : const <String, dynamic>{};
    return Progress(
      playerName: name is String ? cleanName(name) : '',
      levels: {
        if (levels is Map<String, dynamic>)
          for (final MapEntry(:key, :value) in levels.entries)
            if (_levelId.hasMatch(key) && value is Map<String, dynamic>)
              key: LevelRecord.fromJson(value),
      },
      difficulty:
          Difficulty.values.asNameMap()[options['difficulty']] ??
          Difficulty.medium,
      music: options['music'] != false,
      sfx: options['sfx'] != false,
    );
  }

  /// Reads a backup file; throws [FormatException] if it is something else.
  factory Progress.fromBackup(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, dynamic> ||
        json['schema_version'] != schemaVersion ||
        json['levels'] is! Map<String, dynamic>) {
      throw const FormatException('Not a backup of this game');
    }
    return Progress.fromJson(json);
  }

  static const schemaVersion = 1;
  static const maxNameLength = 20;
  static final _levelId = RegExp(r'^\d+-\d+$');

  static String cleanName(String name) {
    final trimmed = name.trim();
    return trimmed.length > maxNameLength
        ? trimmed.substring(0, maxNameLength)
        : trimmed;
  }

  final String playerName;
  final Map<String, LevelRecord> levels;
  final Difficulty difficulty;
  final bool music;
  final bool sfx;

  LevelRecord level(String id) => levels[id] ?? const LevelRecord();

  Progress copyWith({
    String? playerName,
    Map<String, LevelRecord>? levels,
    Difficulty? difficulty,
  }) => Progress(
    playerName: playerName ?? this.playerName,
    levels: levels ?? this.levels,
    difficulty: difficulty ?? this.difficulty,
    music: music,
    sfx: sfx,
  );

  Progress withRecord(String id, LevelRecord record) =>
      copyWith(levels: {...levels, id: level(id).merge(record)});

  /// Name and settings come from [backup]; stars are combined.
  Progress restore(Progress backup) {
    var levels = this.levels;
    for (final MapEntry(:key, :value) in backup.levels.entries) {
      levels = {...levels, key: level(key).merge(value)};
    }
    return backup.copyWith(
      levels: levels,
      playerName: backup.playerName.isEmpty ? playerName : null,
    );
  }

  String encode() => jsonEncode({
    'schema_version': schemaVersion,
    'player_name': playerName,
    'levels': {
      for (final MapEntry(:key, :value) in levels.entries) key: value.toJson(),
    },
    'settings': {'difficulty': difficulty.name, 'music': music, 'sfx': sfx},
  });
}
