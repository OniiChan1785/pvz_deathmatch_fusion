import 'package:flutter_test/flutter_test.dart';
import 'package:pvz_fusion_reborn/controllers/combat_rules.dart';
import 'package:pvz_fusion_reborn/models/plant.dart';
import 'package:pvz_fusion_reborn/models/zombie.dart';

void main() {
  Zombie makeZombie({
    ZombieRole role = ZombieRole.basic,
    int hp = 100,
    int armor = 0,
    double damageReductionNormal = 0,
    bool immuneElectric = false,
    bool immunePoison = false,
    int eclipseTicks = 0,
    int row = 0,
    double col = 5,
  }) {
    return Zombie(
      id: 'test',
      name: 'Test Zombie',
      icon: 'Z',
      role: role,
      row: row,
      col: col,
      hp: hp,
      maxHp: hp,
      armor: armor,
      maxArmor: armor,
      damageReductionNormal: damageReductionNormal,
      isImmuneElectric: immuneElectric,
      isImmunePoison: immunePoison,
      eclipseSuppressedTicks: eclipseTicks,
    );
  }

  test('armor absorbs damage before hp', () {
    final zombie = makeZombie(hp: 100, armor: 50);

    final dealt = CombatRules.applyDamage(zombie, 30);

    expect(dealt, 30);
    expect(zombie.armor, 20);
    expect(zombie.hp, 100);
  });

  test('overflow armor damage reaches hp', () {
    final zombie = makeZombie(hp: 100, armor: 20);

    final dealt = CombatRules.applyDamage(zombie, 45);

    expect(dealt, 45);
    expect(zombie.armor, 0);
    expect(zombie.hp, 75);
  });

  test('bypass armor and eclipse damage hp directly', () {
    final bypassed = makeZombie(hp: 100, armor: 50);
    final eclipsed = makeZombie(hp: 100, armor: 50, eclipseTicks: 20);

    CombatRules.applyDamage(bypassed, 10, bypassArmor: true);
    CombatRules.applyDamage(eclipsed, 10);

    expect(bypassed.hp, 90);
    expect(bypassed.armor, 50);
    expect(eclipsed.hp, 90);
    expect(eclipsed.armor, 50);
  });

  test('eclipse suppresses elemental immunity', () {
    final zombie = makeZombie(immuneElectric: true, immunePoison: true);

    expect(CombatRules.isElectricImmune(zombie), isTrue);
    expect(CombatRules.isPoisonImmune(zombie), isTrue);

    zombie.eclipseSuppressedTicks = 20;

    expect(CombatRules.isElectricImmune(zombie), isFalse);
    expect(CombatRules.isPoisonImmune(zombie), isFalse);
  });

  test('door-style reduction only affects plain pea bullets', () {
    final zombie = makeZombie(damageReductionNormal: 0.8);
    final pea = Bullet(0, 0, '🟢', 100);
    final ice = Bullet(0, 0, '🟢', 100, isIce: true);

    expect(
      CombatRules.damageAfterBulletRules(pea, zombie),
      (100 * (1.0 - zombie.damageReductionNormal)).toInt(),
    );
    expect(CombatRules.damageAfterBulletRules(ice, zombie), 100);
  });

  test('shaman shield blocks nearby control unless eclipsed', () {
    final target = makeZombie(row: 2, col: 6);
    final shaman = makeZombie(role: ZombieRole.shaman, row: 1, col: 7);

    expect(CombatRules.hasShamanShield(target, [target, shaman]), isTrue);
    expect(CombatRules.canApplyControl(target, [target, shaman]), isFalse);

    target.eclipseSuppressedTicks = 10;

    expect(CombatRules.canApplyControl(target, [target, shaman]), isTrue);
  });
}
