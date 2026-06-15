import 'dart:ui';

import '../models/balance_config.dart';
import '../models/plant.dart';
import '../services/game_audio.dart';

enum ElementalReactionId {
  firestorm,
  toxicGale,
  blizzard,
  miasma,
  overload,
  superconduct,
  frostVenom,
  neuroShock,
  decay,
  voidShock,
  holyFire,
  aurora,
  eclipse,
}

class ElementalReactionDefinition {
  final ElementalReactionId id;
  final String balanceKey;
  final PlantElement first;
  final PlantElement second;
  final String label;
  final Color color;
  final String sfxPath;

  const ElementalReactionDefinition({
    required this.id,
    required this.balanceKey,
    required this.first,
    required this.second,
    required this.label,
    required this.color,
    required this.sfxPath,
  });

  ReactionBalance get balance => BalanceConfig.reactions[balanceKey]!;

  bool matches(PlantElement a, PlantElement b) {
    return (a == first && b == second) || (a == second && b == first);
  }
}

abstract final class ElementalReactionController {
  static const definitions = <ElementalReactionDefinition>[
    ElementalReactionDefinition(
      id: ElementalReactionId.firestorm,
      balanceKey: 'firestorm',
      first: PlantElement.fire,
      second: PlantElement.wind,
      label: 'BÃO LỬA',
      color: Color(0xffff6d00),
      sfxPath: GameSfx.reactionFire,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.toxicGale,
      balanceKey: 'toxicGale',
      first: PlantElement.poison,
      second: PlantElement.wind,
      label: 'PHÁT TÁN',
      color: Color(0xffb2ff59),
      sfxPath: GameSfx.reactionPoison,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.blizzard,
      balanceKey: 'blizzard',
      first: PlantElement.ice,
      second: PlantElement.wind,
      label: 'BÃO TUYẾT',
      color: Color(0xff18ffff),
      sfxPath: GameSfx.reactionIce,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.miasma,
      balanceKey: 'miasma',
      first: PlantElement.fire,
      second: PlantElement.poison,
      label: 'KHÓI ĐỘC',
      color: Color(0xff69f0ae),
      sfxPath: GameSfx.reactionPoison,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.overload,
      balanceKey: 'overload',
      first: PlantElement.fire,
      second: PlantElement.electric,
      label: 'QUÁ TẢI',
      color: Color(0xffffab40),
      sfxPath: GameSfx.reactionElectric,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.superconduct,
      balanceKey: 'superconduct',
      first: PlantElement.ice,
      second: PlantElement.electric,
      label: 'SIÊU DẪN',
      color: Color(0xff40c4ff),
      sfxPath: GameSfx.reactionElectric,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.frostVenom,
      balanceKey: 'frostVenom',
      first: PlantElement.ice,
      second: PlantElement.poison,
      label: 'ĐÔNG ĐẶC ĐỘC',
      color: Color(0xff64ffda),
      sfxPath: GameSfx.reactionIce,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.neuroShock,
      balanceKey: 'neuroShock',
      first: PlantElement.electric,
      second: PlantElement.poison,
      label: 'TÊ LIỆT',
      color: Color(0xffea80fc),
      sfxPath: GameSfx.reactionElectric,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.decay,
      balanceKey: 'decay',
      first: PlantElement.poison,
      second: PlantElement.dark,
      label: 'SUY VONG',
      color: Color(0xff7c4dff),
      sfxPath: GameSfx.reactionDark,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.voidShock,
      balanceKey: 'voidShock',
      first: PlantElement.electric,
      second: PlantElement.dark,
      label: 'LỖ ĐEN',
      color: Color(0xff536dfe),
      sfxPath: GameSfx.reactionDark,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.holyFire,
      balanceKey: 'holyFire',
      first: PlantElement.fire,
      second: PlantElement.light,
      label: 'HỎA THIÊNG',
      color: Color(0xffffd740),
      sfxPath: GameSfx.reactionLight,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.aurora,
      balanceKey: 'aurora',
      first: PlantElement.ice,
      second: PlantElement.light,
      label: 'CỰC QUANG',
      color: Color(0xff18ffff),
      sfxPath: GameSfx.reactionLight,
    ),
    ElementalReactionDefinition(
      id: ElementalReactionId.eclipse,
      balanceKey: 'eclipse',
      first: PlantElement.dark,
      second: PlantElement.light,
      label: 'NHẬT THỰC',
      color: Color(0xffffffff),
      sfxPath: GameSfx.reactionLight,
    ),
  ];

  static ElementalReactionDefinition? find(PlantElement a, PlantElement b) {
    for (final definition in definitions) {
      if (definition.matches(a, b)) return definition;
    }
    return null;
  }
}
