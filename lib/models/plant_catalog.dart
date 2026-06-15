part of 'plant.dart';

Plant _plant({
  required String id,
  required String name,
  required String icon,
  required List<PlantElement> elements,
}) {
  final balance = BalanceConfig.plants[id]!;
  return Plant(
    id: id,
    name: name,
    icon: icon,
    hp: balance.hp,
    maxHp: balance.hp,
    attack: balance.attack,
    defense: balance.defense,
    elements: elements,
    cost: balance.cost,
    cooldownTicks: balance.cooldownTicks,
  );
}

final List<Plant> shopPlants = [
  _plant(id: 'p1', name: 'Peashooter', icon: '🌱', elements: const []),
  _plant(
    id: 'p2',
    name: 'Sunflower',
    icon: '🌻',
    elements: [PlantElement.light],
  ),
  _plant(id: 'p3', name: 'Wallnut', icon: '🥔', elements: const []),
  _plant(id: 'p4', name: 'Snow Pea', icon: '❄️', elements: [PlantElement.ice]),
  _plant(
    id: 'p5',
    name: 'Torchwood',
    icon: '🪵',
    elements: [PlantElement.fire],
  ),
  _plant(
    id: 'p6',
    name: 'Lightning Reed',
    icon: '🎋',
    elements: [PlantElement.electric],
  ),
  _plant(
    id: 'p7',
    name: 'Puff-shroom',
    icon: '🍄',
    elements: [PlantElement.poison],
  ),
  _plant(id: 'p8', name: 'Blover', icon: '🌪️', elements: [PlantElement.wind]),
  _plant(
    id: 'p9',
    name: 'Shadow Shroom',
    icon: '🌑',
    elements: [PlantElement.dark],
  ),
  _plant(
    id: 'p10',
    name: 'Light Bloom',
    icon: '☀️',
    elements: [PlantElement.light],
  ),
];

final Plant doublePeashooter = _plant(
  id: 'f1',
  name: 'Double Pea',
  icon: '🌿',
  elements: const [],
);

final Plant solarShooter = _plant(
  id: 'f2',
  name: 'Solar Shooter',
  icon: '🌞',
  elements: [PlantElement.light],
);

final Plant twinSunflower = _plant(
  id: 'f10',
  name: 'Twin Sunflower',
  icon: '🌼',
  elements: [PlantElement.light],
);

final Plant frozenPea = _plant(
  id: 'f3',
  name: 'Frozen Pea',
  icon: '🥶',
  elements: [PlantElement.ice],
);

final Plant firePea = _plant(
  id: 'f4',
  name: 'Fire Pea',
  icon: '☄️',
  elements: [PlantElement.fire],
);

final Plant magmaNut = _plant(
  id: 'f5',
  name: 'Magma Nut',
  icon: '🌋',
  elements: [PlantElement.fire],
);

final Plant electricPea = _plant(
  id: 'f6',
  name: 'Electric Pea',
  icon: '🌩️',
  elements: [PlantElement.electric],
);

final Plant plasmaNut = _plant(
  id: 'f7',
  name: 'Plasma Nut',
  icon: '🔋',
  elements: [PlantElement.electric],
);

final Plant toxicPea = _plant(
  id: 'f8',
  name: 'Toxic Pea',
  icon: '🤢',
  elements: [PlantElement.poison],
);

final Plant toxicNut = _plant(
  id: 'f9',
  name: 'Toxic Nut',
  icon: '🧫',
  elements: [PlantElement.poison],
);

final Plant galePea = _plant(
  id: 'f11',
  name: 'Gale Pea',
  icon: '🍃',
  elements: [PlantElement.wind],
);

final Plant shadowPea = _plant(
  id: 'f12',
  name: 'Shadow Pea',
  icon: '🖤',
  elements: [PlantElement.dark],
);

final Plant radiantBloom = _plant(
  id: 'f13',
  name: 'Radiant Bloom',
  icon: '🌟',
  elements: [PlantElement.light],
);

final List<Plant> fusionPlants = [
  doublePeashooter,
  twinSunflower,
  solarShooter,
  frozenPea,
  firePea,
  magmaNut,
  electricPea,
  plasmaNut,
  toxicPea,
  toxicNut,
  galePea,
  shadowPea,
  radiantBloom,
];

final List<FusionRecipe> fusionRecipes = [
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[0],
    result: doublePeashooter,
    description: 'Bắn 2 viên đậu mỗi nhịp, giữ lane tốt hơn Peashooter.',
  ),
  FusionRecipe(
    first: shopPlants[1],
    second: shopPlants[1],
    result: twinSunflower,
    description: 'Sinh nhiều Sun hơn, dùng để kéo kinh tế giữa trận.',
  ),
  FusionRecipe(
    first: shopPlants[1],
    second: shopPlants[0],
    result: solarShooter,
    description: 'Vừa bắn vừa hỗ trợ tạo Sun bằng hệ Ánh Sáng.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[3],
    result: frozenPea,
    description: 'Đạn Băng làm chậm, mở phản ứng Băng.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[4],
    result: firePea,
    description: 'Đạn Lửa sát thương cao, mở phản ứng Lửa.',
  ),
  FusionRecipe(
    first: shopPlants[2],
    second: shopPlants[4],
    result: magmaNut,
    description: 'Tường Lửa siêu trâu, phản đòn bằng nguyên tố Lửa.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[5],
    result: electricPea,
    description: 'Đạn Điện lan sát thương sang zombie gần đó.',
  ),
  FusionRecipe(
    first: shopPlants[2],
    second: shopPlants[5],
    result: plasmaNut,
    description: 'Tường Điện gây phản damage khi bị cắn.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[6],
    result: toxicPea,
    description: 'Đạn Độc rút máu theo thời gian.',
  ),
  FusionRecipe(
    first: shopPlants[2],
    second: shopPlants[6],
    result: toxicNut,
    description: 'Tường Độc làm zombie bị nhiễm độc khi cắn.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[7],
    result: galePea,
    description: 'Đạn Gió đẩy lùi zombie và mở phản ứng Gió.',
  ),
  FusionRecipe(
    first: shopPlants[0],
    second: shopPlants[8],
    result: shadowPea,
    description: 'Đạn Bóng Tối hút máu để hồi cây bắn.',
  ),
  FusionRecipe(
    first: shopPlants[1],
    second: shopPlants[9],
    result: radiantBloom,
    description: 'Ánh Sáng hồi đồng minh và có tỷ lệ rơi Sun.',
  ),
];

Plant? checkFusionRecipe(Plant p1, Plant p2) {
  for (final recipe in fusionRecipes) {
    if (recipe.matches(p1, p2)) return recipe.result;
  }
  return null;
}
