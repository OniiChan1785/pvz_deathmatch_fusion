import 'balance_config.dart';
import 'plant.dart';

enum ZombieRole {
  basic,
  conehead,
  buckethead,
  door,
  runner,
  electric,
  toxic,
  digger,
  shaman,
  kamikaze,
}

class Zombie {
  final String id;
  final String name;
  final String icon;
  final ZombieRole role;

  int row;
  double col;

  int hp;
  final int maxHp;
  int armor;
  final int maxArmor;

  final int attack;
  final double baseSpeed;
  double speed;
  int slowDurationTicks;
  int poisonDurationTicks;
  int freezeDurationTicks;
  int stunDurationTicks;
  int decayCurseTicks;
  int blindTicks;
  int eclipseSuppressedTicks;
  int diggerWarningTicks;
  int kamikazeFuseTicks;
  int shamanPulseTicks;
  bool isUnderground;
  int reactionCooldownTicks;
  Map<PlantElement, int> elementMarks;

  final double damageReductionNormal;
  final bool isImmuneElectric;
  final bool isImmunePoison;

  Zombie({
    required this.id,
    required this.name,
    required this.icon,
    this.role = ZombieRole.basic,
    required this.row,
    required this.col,
    required this.hp,
    required this.maxHp,
    this.armor = 0,
    this.maxArmor = 0,
    this.attack = 50,
    this.baseSpeed = 0.02,
    this.speed = 0.02,
    this.slowDurationTicks = 0,
    this.poisonDurationTicks = 0,
    this.freezeDurationTicks = 0,
    this.stunDurationTicks = 0,
    this.decayCurseTicks = 0,
    this.blindTicks = 0,
    this.eclipseSuppressedTicks = 0,
    this.diggerWarningTicks = 0,
    this.kamikazeFuseTicks = 0,
    this.shamanPulseTicks = 0,
    this.isUnderground = false,
    this.reactionCooldownTicks = 0,
    Map<PlantElement, int>? elementMarks,
    this.damageReductionNormal = 0.0,
    this.isImmuneElectric = false,
    this.isImmunePoison = false,
  }) : elementMarks = elementMarks ?? {};
}

class ZombieDefinition {
  final String spawnKey;
  final String id;
  final String name;
  final String icon;
  final ZombieRole role;
  final int hp;
  final int maxHp;
  final int armor;
  final int maxArmor;
  final int attack;
  final double baseSpeed;
  final double damageReductionNormal;
  final bool isImmuneElectric;
  final bool isImmunePoison;
  final bool startsUnderground;
  final int budgetCost;
  final String description;

  const ZombieDefinition({
    required this.spawnKey,
    required this.id,
    required this.name,
    required this.icon,
    required this.role,
    required this.hp,
    required this.maxHp,
    this.armor = 0,
    this.maxArmor = 0,
    this.attack = 50,
    this.baseSpeed = 0.02,
    this.damageReductionNormal = 0.0,
    this.isImmuneElectric = false,
    this.isImmunePoison = false,
    this.startsUnderground = false,
    required this.budgetCost,
    required this.description,
  });

  Zombie create({required int row, double col = 12.0}) {
    return Zombie(
      id: id,
      name: name,
      icon: icon,
      role: role,
      row: row,
      col: col,
      hp: hp,
      maxHp: maxHp,
      armor: armor,
      maxArmor: maxArmor,
      attack: attack,
      baseSpeed: baseSpeed,
      speed: baseSpeed,
      damageReductionNormal: damageReductionNormal,
      isImmuneElectric: isImmuneElectric,
      isImmunePoison: isImmunePoison,
      isUnderground: startsUnderground,
      diggerWarningTicks: role == ZombieRole.digger
          ? BalanceConfig.diggerWarningTicks
          : 0,
      kamikazeFuseTicks: role == ZombieRole.kamikaze
          ? BalanceConfig.kamikazeFuseTicks
          : 0,
      shamanPulseTicks: role == ZombieRole.shaman
          ? BalanceConfig.shamanPulseTicks
          : 0,
    );
  }
}

ZombieDefinition _zombieDefinition({
  required String spawnKey,
  required String id,
  required String name,
  required String icon,
  required ZombieRole role,
  bool isImmuneElectric = false,
  bool isImmunePoison = false,
  bool startsUnderground = false,
  required String description,
}) {
  final balance = BalanceConfig.zombies[spawnKey]!;
  return ZombieDefinition(
    spawnKey: spawnKey,
    id: id,
    name: name,
    icon: icon,
    role: role,
    hp: balance.hp,
    maxHp: balance.hp,
    armor: balance.armor,
    maxArmor: balance.armor,
    attack: balance.attack,
    baseSpeed: balance.speed,
    damageReductionNormal: balance.normalReduction,
    isImmuneElectric: isImmuneElectric,
    isImmunePoison: isImmunePoison,
    startsUnderground: startsUnderground,
    budgetCost: balance.budgetCost,
    description: description,
  );
}

final List<ZombieDefinition> zombieDefinitions = [
  _zombieDefinition(
    spawnKey: 'Basic',
    id: 'z1',
    name: 'Basic',
    icon: '🧟‍♂️',
    role: ZombieRole.basic,
    description: 'Zombie thường, dùng để tạo áp lực đầu game.',
  ),
  _zombieDefinition(
    spawnKey: 'Conehead',
    id: 'z7',
    name: 'Conehead',
    icon: '🔺🧟',
    role: ZombieRole.conehead,
    description: 'Máu cao hơn Basic, xuất hiện sau giai đoạn mở màn.',
  ),
  _zombieDefinition(
    spawnKey: 'Bucket',
    id: 'z4',
    name: 'Bucket',
    icon: '🪖🧟',
    role: ZombieRole.buckethead,
    description: 'Có giáp dày, cần sát thương ổn định hoặc phá giáp.',
  ),
  _zombieDefinition(
    spawnKey: 'Door',
    id: 'z3',
    name: 'Door',
    icon: '🚪🧟',
    role: ZombieRole.door,
    description: 'Kháng 80% sát thương đạn đậu thường.',
  ),
  _zombieDefinition(
    spawnKey: 'Runner',
    id: 'z2',
    name: 'Runner',
    icon: '🏃‍♂️',
    role: ZombieRole.runner,
    description: 'Chạy nhanh, ép người chơi phản ứng bằng tay/xẻng.',
  ),
  _zombieDefinition(
    spawnKey: 'Electric',
    id: 'z5',
    name: 'Electric',
    icon: '⚡🧟',
    role: ZombieRole.electric,
    isImmuneElectric: true,
    description: 'Miễn nhiễm Điện trừ khi bị Nhật Thực vô hiệu hóa.',
  ),
  _zombieDefinition(
    spawnKey: 'Toxic',
    id: 'z6',
    name: 'Toxic',
    icon: '☣️🧟',
    role: ZombieRole.toxic,
    isImmunePoison: true,
    description: 'Miễn nhiễm Độc trừ khi bị Nhật Thực vô hiệu hóa.',
  ),
  _zombieDefinition(
    spawnKey: 'Digger',
    id: 'z8',
    name: 'Digger',
    icon: '⛏️🧟',
    role: ZombieRole.digger,
    startsUnderground: true,
    description: 'Đào hầm né đạn rồi trồi sau sân để cắn kinh tế.',
  ),
  _zombieDefinition(
    spawnKey: 'Shaman',
    id: 'z9',
    name: 'Element Shaman',
    icon: '🧙🧟',
    role: ZombieRole.shaman,
    description: 'Tạo khiên chặn chậm, choáng, độc, mù quanh đồng bọn.',
  ),
  _zombieDefinition(
    spawnKey: 'Kamikaze',
    id: 'z10',
    name: 'Kamikaze',
    icon: '💣🧟',
    role: ZombieRole.kamikaze,
    description: 'Chạm cây là nổ bay cây đó, máu thấp nhưng rất nguy hiểm.',
  ),
];

ZombieDefinition zombieDefinitionFor(String spawnKey) {
  return zombieDefinitions.firstWhere(
    (definition) => definition.spawnKey == spawnKey,
    orElse: () => zombieDefinitions.first,
  );
}
