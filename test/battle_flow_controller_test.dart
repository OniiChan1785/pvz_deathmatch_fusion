import 'package:flutter_test/flutter_test.dart';
import 'package:pvz_fusion_reborn/controllers/battle_flow_controller.dart';
import 'package:pvz_fusion_reborn/models/level_config.dart';

void main() {
  test('normal battle opens with only basic pressure', () {
    const flow = BattleFlowController(normalBattleLevel);

    expect(flow.waveLabel(0), 'Mở màn');
    expect(flow.spawnPoolFor(0), ['Basic']);
    expect(flow.nextWaveText(0), contains('Basic'));
  });

  test('windy valley adds kamikaze pressure only in late wave', () {
    const flow = BattleFlowController(windyValleyLevel);

    expect(flow.spawnPoolFor(40), isNot(contains('Kamikaze')));
    expect(flow.spawnPoolFor(170), contains('Kamikaze'));
  });

  test('toxic marsh unlocks toxic and shaman pressure by phase', () {
    const flow = BattleFlowController(toxicMarshLevel);

    expect(flow.spawnPoolFor(40), isNot(contains('Toxic')));
    expect(flow.spawnPoolFor(55), contains('Toxic'));
    expect(flow.spawnPoolFor(115), contains('Shaman'));
  });
}
