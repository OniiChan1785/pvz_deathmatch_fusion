import 'package:flutter_test/flutter_test.dart';
import 'package:pvz_fusion_reborn/controllers/elemental_reaction_controller.dart';
import 'package:pvz_fusion_reborn/models/plant.dart';

void main() {
  test('finds reactions regardless of element order', () {
    final forward = ElementalReactionController.find(
      PlantElement.fire,
      PlantElement.wind,
    );
    final reverse = ElementalReactionController.find(
      PlantElement.wind,
      PlantElement.fire,
    );

    expect(forward?.id, ElementalReactionId.firestorm);
    expect(reverse?.id, ElementalReactionId.firestorm);
    expect(forward?.label, 'BÃO LỬA');
  });

  test('does not create a reaction for unsupported pairs', () {
    final definition = ElementalReactionController.find(
      PlantElement.light,
      PlantElement.poison,
    );

    expect(definition, isNull);
  });

  test('every reaction definition has a matching balance entry', () {
    for (final definition in ElementalReactionController.definitions) {
      expect(definition.balance, isNotNull);
    }
  });
}
