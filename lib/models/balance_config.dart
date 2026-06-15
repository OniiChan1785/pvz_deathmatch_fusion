class PlantBalance {
  final int hp;
  final int attack;
  final int defense;
  final int cost;
  final int cooldownTicks;

  const PlantBalance({
    required this.hp,
    required this.attack,
    this.defense = 0,
    required this.cost,
    this.cooldownTicks = 100,
  });
}

class ZombieBalance {
  final int hp;
  final int armor;
  final int attack;
  final double speed;
  final double normalReduction;
  final int budgetCost;

  const ZombieBalance({
    required this.hp,
    this.armor = 0,
    this.attack = 50,
    this.speed = 0.02,
    this.normalReduction = 0.0,
    required this.budgetCost,
  });
}

class ReactionBalance {
  final int damage;
  final int durationTicks;
  final int radiusTicks;

  const ReactionBalance({
    this.damage = 0,
    this.durationTicks = 0,
    this.radiusTicks = 0,
  });
}

class WavePhase {
  final int startTick;
  final int endTick;
  final String label;
  final int spawnIntervalTicks;
  final int baseBudget;
  final int burstBudget;
  final int burstEveryTicks;
  final List<String> pool;
  final bool includeDiggerOutpostDigger;
  final bool extraWindyValleyKamikaze;

  const WavePhase({
    required this.startTick,
    required this.endTick,
    required this.label,
    required this.spawnIntervalTicks,
    required this.baseBudget,
    this.burstBudget = 0,
    this.burstEveryTicks = 0,
    required this.pool,
    this.includeDiggerOutpostDigger = false,
    this.extraWindyValleyKamikaze = false,
  });

  bool contains(int tick) => tick >= startTick && tick < endTick;

  int budgetFor(int tick) {
    if (burstBudget <= 0 || burstEveryTicks <= 0) return baseBudget;
    return tick % burstEveryTicks == 0 ? burstBudget : baseBudget;
  }
}

abstract final class BalanceConfig {
  static const ticksPerSecond = 20;
  static const waveProgressTicks = 220;

  static const reactionCooldownTicks = 60;
  static const elementMarkTicks = 90;
  static const eclipseCooldownTicks = 160;

  static const diggerWarningTicks = 120;
  static const kamikazeFuseTicks = 90;
  static const shamanPulseTicks = 40;

  static const normalDiggerEmergeTriggerCol = 2.2;
  static const normalDiggerEmergeCol = 1.2;
  static const outpostDiggerEmergeTriggerCol = 4.2;
  static const outpostDiggerEmergeCol = 3.2;

  static const plants = <String, PlantBalance>{
    'p1': PlantBalance(hp: 300, attack: 24, cost: 100, cooldownTicks: 85),
    'p2': PlantBalance(hp: 260, attack: 0, cost: 50, cooldownTicks: 120),
    'p3': PlantBalance(
      hp: 3600,
      attack: 0,
      defense: 50,
      cost: 50,
      cooldownTicks: 150,
    ),
    'p4': PlantBalance(hp: 300, attack: 18, cost: 150, cooldownTicks: 180),
    'p5': PlantBalance(hp: 500, attack: 0, cost: 150, cooldownTicks: 220),
    'p6': PlantBalance(hp: 280, attack: 14, cost: 125, cooldownTicks: 170),
    'p7': PlantBalance(hp: 260, attack: 14, cost: 75, cooldownTicks: 130),
    'p8': PlantBalance(hp: 260, attack: 12, cost: 100, cooldownTicks: 150),
    'p9': PlantBalance(hp: 280, attack: 18, cost: 125, cooldownTicks: 160),
    'p10': PlantBalance(hp: 300, attack: 10, cost: 125, cooldownTicks: 150),
    'f1': PlantBalance(hp: 500, attack: 42, cost: 0),
    'f2': PlantBalance(hp: 400, attack: 22, cost: 0),
    'f3': PlantBalance(hp: 500, attack: 30, cost: 0),
    'f4': PlantBalance(hp: 500, attack: 60, cost: 0),
    'f5': PlantBalance(hp: 7000, attack: 0, defense: 100, cost: 0),
    'f6': PlantBalance(hp: 500, attack: 30, cost: 0),
    'f7': PlantBalance(hp: 5000, attack: 0, defense: 80, cost: 0),
    'f8': PlantBalance(hp: 500, attack: 25, cost: 0),
    'f9': PlantBalance(hp: 4500, attack: 0, defense: 60, cost: 0),
    'f10': PlantBalance(hp: 420, attack: 0, cost: 0),
    'f11': PlantBalance(hp: 500, attack: 24, cost: 0),
    'f12': PlantBalance(hp: 500, attack: 30, cost: 0),
    'f13': PlantBalance(hp: 430, attack: 16, cost: 0),
  };

  static const zombies = <String, ZombieBalance>{
    'Basic': ZombieBalance(hp: 220, attack: 45, budgetCost: 1),
    'Conehead': ZombieBalance(hp: 320, attack: 50, speed: 0.021, budgetCost: 2),
    'Bucket': ZombieBalance(hp: 300, armor: 200, budgetCost: 3),
    'Door': ZombieBalance(hp: 250, normalReduction: 0.8, budgetCost: 3),
    'Runner': ZombieBalance(hp: 160, attack: 40, speed: 0.045, budgetCost: 2),
    'Electric': ZombieBalance(hp: 350, budgetCost: 4),
    'Toxic': ZombieBalance(hp: 350, budgetCost: 4),
    'Digger': ZombieBalance(hp: 240, attack: 38, speed: 0.05, budgetCost: 4),
    'Shaman': ZombieBalance(hp: 280, attack: 32, speed: 0.018, budgetCost: 5),
    'Kamikaze': ZombieBalance(
      hp: 150,
      attack: 9999,
      speed: 0.055,
      budgetCost: 4,
    ),
  };

  static const reactions = <String, ReactionBalance>{
    'firestorm': ReactionBalance(damage: 45, durationTicks: 60),
    'toxicGale': ReactionBalance(durationTicks: 140),
    'blizzard': ReactionBalance(durationTicks: 60),
    'miasma': ReactionBalance(durationTicks: 100),
    'overload': ReactionBalance(damage: 35),
    'superconduct': ReactionBalance(),
    'frostVenom': ReactionBalance(durationTicks: 220, radiusTicks: 140),
    'neuroShock': ReactionBalance(durationTicks: 50),
    'decay': ReactionBalance(durationTicks: 140, radiusTicks: 80),
    'voidShock': ReactionBalance(durationTicks: 16),
    'holyFire': ReactionBalance(damage: 32),
    'aurora': ReactionBalance(durationTicks: 120, radiusTicks: 60),
    'eclipse': ReactionBalance(durationTicks: 100),
  };

  static const wavePhases = <WavePhase>[
    WavePhase(
      startTick: 0,
      endTick: 21,
      label: 'Mở màn',
      spawnIntervalTicks: 10,
      baseBudget: 1,
      pool: ['Basic'],
    ),
    WavePhase(
      startTick: 21,
      endTick: 40,
      label: 'Chuẩn bị',
      spawnIntervalTicks: 9,
      baseBudget: 2,
      pool: ['Basic', 'Basic', 'Basic', 'Conehead'],
    ),
    WavePhase(
      startTick: 40,
      endTick: 55,
      label: 'Chuẩn bị',
      spawnIntervalTicks: 9,
      baseBudget: 2,
      pool: ['Basic', 'Basic', 'Conehead', 'Door', 'Bucket'],
    ),
    WavePhase(
      startTick: 55,
      endTick: 115,
      label: 'Cờ 1',
      spawnIntervalTicks: 6,
      baseBudget: 3,
      burstBudget: 4,
      burstEveryTicks: 18,
      pool: ['Basic', 'Basic', 'Basic', 'Conehead', 'Conehead', 'Door'],
      includeDiggerOutpostDigger: true,
    ),
    WavePhase(
      startTick: 115,
      endTick: 170,
      label: 'Cờ 2',
      spawnIntervalTicks: 5,
      baseBudget: 4,
      burstBudget: 6,
      burstEveryTicks: 15,
      pool: [
        'Basic',
        'Basic',
        'Conehead',
        'Runner',
        'Door',
        'Bucket',
        'Digger',
      ],
    ),
    WavePhase(
      startTick: 170,
      endTick: 999999,
      label: 'Cờ 3',
      spawnIntervalTicks: 4,
      baseBudget: 6,
      burstBudget: 9,
      burstEveryTicks: 16,
      pool: [
        'Basic',
        'Conehead',
        'Runner',
        'Door',
        'Bucket',
        'Digger',
        'Electric',
        'Toxic',
        'Kamikaze',
        'Shaman',
      ],
      extraWindyValleyKamikaze: true,
    ),
  ];

  static WavePhase wavePhaseFor(int tick) {
    return wavePhases.firstWhere(
      (phase) => phase.contains(tick),
      orElse: () => wavePhases.last,
    );
  }
}
