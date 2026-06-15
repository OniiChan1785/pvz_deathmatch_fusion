import 'dart:math';

import '../models/balance_config.dart';
import '../models/level_config.dart';
import '../models/zombie.dart';

class BattleFlowController {
  final LevelConfig level;

  const BattleFlowController(this.level);

  bool get isWindyValley => level.environment == LevelEnvironment.windyValley;
  bool get isDiggerOutpost =>
      level.environment == LevelEnvironment.diggerOutpost;
  bool get isToxicMarsh => level.environment == LevelEnvironment.toxicMarsh;
  bool get isClimateCore => level.environment == LevelEnvironment.climateCore;
  bool get isEclipseGate => level.environment == LevelEnvironment.eclipseGate;

  bool isNormalTestLevel() {
    return level.environment == LevelEnvironment.basic && level.number == 0;
  }

  double waveProgress(int gameTick) {
    return (gameTick / BalanceConfig.waveProgressTicks).clamp(0.0, 1.0);
  }

  WavePhase phaseFor(int gameTick) => BalanceConfig.wavePhaseFor(gameTick);

  String waveLabel(int gameTick) => phaseFor(gameTick).label;

  int spawnIntervalFor(int gameTick) => phaseFor(gameTick).spawnIntervalTicks;

  int spawnBudgetFor(int gameTick) => phaseFor(gameTick).budgetFor(gameTick);

  String nextWaveText(int gameTick) {
    final budget = spawnBudgetFor(gameTick);
    final seen = <String>{};
    final definitions = spawnPoolFor(gameTick)
        .map(zombieDefinitionFor)
        .where((definition) => definition.budgetCost <= budget)
        .where((definition) => seen.add(definition.spawnKey))
        .take(4)
        .map((definition) => '${definition.icon} ${definition.name}')
        .toList();
    return definitions.isEmpty ? 'Basic' : definitions.join(', ');
  }

  List<String> spawnPoolFor(int gameTick) {
    final phase = phaseFor(gameTick);
    return [
      ...phase.pool,
      if (phase.includeDiggerOutpostDigger && isDiggerOutpost) 'Digger',
      if (phase.extraWindyValleyKamikaze && isWindyValley) ...[
        'Kamikaze',
        'Kamikaze',
      ],
      if (isToxicMarsh && gameTick >= 55) ...['Toxic', 'Toxic'],
      if (isToxicMarsh && gameTick >= 115) 'Shaman',
      if (isClimateCore && gameTick >= 55) ...['Bucket', 'Door'],
      if (isClimateCore && gameTick >= 115) ...['Kamikaze', 'Electric'],
      if (isEclipseGate && gameTick >= 40) ...['Bucket', 'Door', 'Digger'],
      if (isEclipseGate && gameTick >= 115) ...[
        'Kamikaze',
        'Shaman',
        'Electric',
        'Toxic',
      ],
    ];
  }

  List<String> buildBudgetedSpawnBatch(int gameTick, {Random? rng}) {
    final random = rng ?? Random();
    var budget = spawnBudgetFor(gameTick);
    final batch = <String>[];
    final allowed = spawnPoolFor(gameTick)
        .map(zombieDefinitionFor)
        .where((definition) => definition.budgetCost <= budget)
        .toList();

    while (budget > 0 && allowed.isNotEmpty && batch.length < 5) {
      final affordable = allowed
          .where((definition) => definition.budgetCost <= budget)
          .toList();
      if (affordable.isEmpty) break;

      final chosen = affordable[random.nextInt(affordable.length)];
      batch.add(chosen.spawnKey);
      budget -= chosen.budgetCost;

      if (chosen.role == ZombieRole.shaman ||
          chosen.role == ZombieRole.kamikaze ||
          chosen.role == ZombieRole.digger) {
        allowed.removeWhere((definition) => definition.role == chosen.role);
      }
    }

    if (batch.isEmpty) batch.add('Basic');
    return batch;
  }
}
