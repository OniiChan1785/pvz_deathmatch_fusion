import 'balance_config.dart';

part 'plant_catalog.dart';

class Bullet {
  final int row;
  double col;
  String icon;
  int damage;
  bool isIce;
  bool isFire;
  bool isElectric;
  bool isPoison;
  bool isWind;
  bool isDark;
  bool isLight;
  int? sourceIndex;

  Bullet(
    this.row,
    this.col,
    this.icon,
    this.damage, {
    this.isIce = false,
    this.isFire = false,
    this.isElectric = false,
    this.isPoison = false,
    this.isWind = false,
    this.isDark = false,
    this.isLight = false,
    this.sourceIndex,
  });
}

enum PlantElement { fire, ice, poison, electric, wind, light, dark }

enum Rarity { common, rare, epic, legendary, mythic, ancient, divine }

enum CursorMode { none, hand, shovel }

class Plant {
  final String id;
  final String name;
  final String icon;
  int hp;
  final int maxHp;
  int mana;
  final int maxMana;
  final int attack;
  final int defense;
  final double attackSpeed;
  final int range;
  final double critRate;
  final double critDamage;
  final List<PlantElement> elements;
  final Rarity rarity;
  final int cost;
  final int cooldownTicks;

  Plant({
    required this.id,
    required this.name,
    required this.icon,
    required this.hp,
    required this.maxHp,
    this.mana = 0,
    this.maxMana = 100,
    required this.attack,
    this.defense = 0,
    this.attackSpeed = 1.0,
    this.range = 12,
    this.critRate = 0.0,
    this.critDamage = 1.5,
    this.elements = const <PlantElement>[],
    this.rarity = Rarity.common,
    required this.cost,
    this.cooldownTicks = 100,
  });
}

Plant clonePlant(Plant plant) {
  return Plant(
    id: plant.id,
    name: plant.name,
    icon: plant.icon,
    hp: plant.hp,
    maxHp: plant.maxHp,
    mana: plant.mana,
    maxMana: plant.maxMana,
    attack: plant.attack,
    defense: plant.defense,
    attackSpeed: plant.attackSpeed,
    range: plant.range,
    critRate: plant.critRate,
    critDamage: plant.critDamage,
    elements: plant.elements,
    rarity: plant.rarity,
    cost: plant.cost,
    cooldownTicks: plant.cooldownTicks,
  );
}

class FusionRecipe {
  final Plant first;
  final Plant second;
  final Plant result;
  final String description;

  const FusionRecipe({
    required this.first,
    required this.second,
    required this.result,
    required this.description,
  });

  bool matches(Plant a, Plant b) {
    return (a.name == first.name && b.name == second.name) ||
        (a.name == second.name && b.name == first.name);
  }
}
