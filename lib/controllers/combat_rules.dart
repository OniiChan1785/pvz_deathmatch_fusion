import '../models/plant.dart';
import '../models/zombie.dart';

abstract final class CombatRules {
  static PlantElement? bulletElement(Bullet bullet) {
    if (bullet.isFire) return PlantElement.fire;
    if (bullet.isIce) return PlantElement.ice;
    if (bullet.isElectric) return PlantElement.electric;
    if (bullet.isPoison) return PlantElement.poison;
    if (bullet.isWind) return PlantElement.wind;
    if (bullet.isDark) return PlantElement.dark;
    if (bullet.isLight) return PlantElement.light;
    return null;
  }

  static bool hasElementPair(
    PlantElement a,
    PlantElement b,
    PlantElement x,
    PlantElement y,
  ) {
    return (a == x && b == y) || (a == y && b == x);
  }

  static bool isElectricImmune(Zombie zombie) {
    return zombie.eclipseSuppressedTicks <= 0 && zombie.isImmuneElectric;
  }

  static bool isPoisonImmune(Zombie zombie) {
    return zombie.eclipseSuppressedTicks <= 0 && zombie.isImmunePoison;
  }

  static bool hasShamanShield(Zombie zombie, Iterable<Zombie> zombies) {
    return zombies.any(
      (other) =>
          other.role == ZombieRole.shaman &&
          other.hp > 0 &&
          other.eclipseSuppressedTicks <= 0 &&
          (other.row - zombie.row).abs() <= 1 &&
          (other.col - zombie.col).abs() <= 2.6,
    );
  }

  static bool canApplyControl(Zombie zombie, Iterable<Zombie> zombies) {
    return zombie.eclipseSuppressedTicks > 0 ||
        !hasShamanShield(zombie, zombies);
  }

  static bool isPlainBullet(Bullet bullet) {
    return !bullet.isFire &&
        !bullet.isIce &&
        !bullet.isElectric &&
        !bullet.isPoison &&
        !bullet.isWind &&
        !bullet.isDark &&
        !bullet.isLight;
  }

  static bool isDoorReducedBullet(Bullet bullet) {
    return bullet.icon.trim() == '🟢' &&
        !bullet.isIce &&
        !bullet.isElectric &&
        !bullet.isPoison;
  }

  static int damageAfterBulletRules(Bullet bullet, Zombie zombie) {
    var damage = bullet.damage;
    if (isDoorReducedBullet(bullet)) {
      damage = (damage * (1.0 - zombie.damageReductionNormal)).toInt();
    }
    if (bullet.isElectric && isElectricImmune(zombie)) return 0;
    if (bullet.isPoison && isPoisonImmune(zombie)) return 0;
    return damage;
  }

  static int damageAfterImmunityRules(Bullet bullet, Zombie zombie) {
    if (bullet.isElectric && isElectricImmune(zombie)) return 0;
    if (bullet.isPoison && isPoisonImmune(zombie)) return 0;
    return bullet.damage;
  }

  static int applyDamage(
    Zombie zombie,
    int rawDamage, {
    bool bypassArmor = false,
  }) {
    final before = zombie.hp + zombie.armor;
    if (bypassArmor || zombie.eclipseSuppressedTicks > 0) {
      zombie.hp -= rawDamage;
    } else if (zombie.armor > 0) {
      if (zombie.armor >= rawDamage) {
        zombie.armor -= rawDamage;
      } else {
        final remainder = rawDamage - zombie.armor;
        zombie.armor = 0;
        zombie.hp -= remainder;
      }
    } else {
      zombie.hp -= rawDamage;
    }
    return before - (zombie.hp + zombie.armor);
  }
}
