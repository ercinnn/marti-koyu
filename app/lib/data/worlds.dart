import 'progress.dart';

/// The planned worlds and the rules for opening them.
class World {
  const World(this.number, this.name);

  final int number;
  final String name;

  static const levelCount = 5;

  List<String> get levelIds => [
    for (var i = 1; i <= levelCount; i++) '$number-$i',
  ];
}

const worlds = [
  World(1, 'İskele'),
  World(2, 'Çarşı'),
  World(3, 'Zeytinlik'),
  World(4, 'Fener'),
];

/// Levels that exist in assets/levels. A test keeps this list correct.
const availableLevels = {'1-1'};

/// Stars needed in the previous world, out of 15.
const starsForNextWorld = 9;

extension Unlocks on Progress {
  int starsIn(World world) =>
      world.levelIds.fold(0, (sum, id) => sum + level(id).starCount);

  bool isWorldOpen(World world) =>
      world.number == 1 ||
      starsIn(worlds[world.number - 2]) >= starsForNextWorld;

  /// The first level opens with its world, the others after the one before.
  bool isLevelOpen(World world, String id) {
    final index = world.levelIds.indexOf(id);
    return isWorldOpen(world) &&
        (index == 0 || level(world.levelIds[index - 1]).finished);
  }
}
