import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../controllers/battle_flow_controller.dart';
import '../controllers/combat_rules.dart';
import '../controllers/elemental_reaction_controller.dart';
import '../models/battle_effect.dart';
import '../models/balance_config.dart';
import '../models/level_config.dart';
import '../models/plant.dart';
import '../models/zombie.dart';
import '../services/game_audio.dart';
import '../widgets/audio_settings_dialog.dart';
import '../widgets/battle_top_bar.dart';
import '../widgets/board_icon.dart';
import '../widgets/pause_overlay.dart';
import '../widgets/recipe_board.dart';
import '../widgets/shop_sidebar.dart';

class BattleScreen extends StatefulWidget {
  final LevelConfig level;

  const BattleScreen({super.key, this.level = normalBattleLevel});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  int sun = 600;
  Plant? selectedPlant;
  CursorMode currentMode = CursorMode.none;
  bool isPaused = false;
  bool plantCooldownsEnabled = true;
  bool isHoldingSunCollect = false;
  int? skipTapAfterSunCollectIndex;
  int? movingPlantIndex;
  int handCooldownTicks = 0;

  List<Plant?> board = List<Plant?>.filled(72, null);
  List<int> sunLifespans = List<int>.filled(72, 0);
  List<int> sunValues = List<int>.filled(72, 25);
  List<int> plantSunTimers = List<int>.filled(72, 0);
  List<int> plantStunTimers = List<int>.filled(72, 0);
  List<int> lightningLifespans = List<int>.filled(72, 0);
  Set<int> toxicMudCells = {};
  List<Bullet> bullets = [];
  List<DamageText> damageTexts = [];
  List<FloatingLabel> floatingLabels = [];
  List<EffectBurst> effectBursts = [];
  List<FieldHazard> hazards = [];
  List<Zombie> zombies = [];
  late final BattleFlowController _flow;
  Map<String, int> plantCooldowns = {
    for (final plant in shopPlants) plant.id: 0,
  };
  Timer? gameLoop;
  int tickCount = 0;
  int gameTick = 0;
  int eclipseCooldownTicks = 0;
  int windLane = -1;
  int windTicksLeft = 0;

  @override
  void initState() {
    super.initState();
    _flow = BattleFlowController(widget.level);
    _setupLevelEnvironment();
    GameAudio.playLevelMusic(widget.level);
    startGameLoop();
  }

  @override
  void dispose() {
    gameLoop?.cancel();
    super.dispose();
  }

  bool hasZombieInRow(int row, int plantCol) {
    return zombies.any((z) => z.row == row && z.col >= plantCol);
  }

  void _tickCooldowns() {
    for (final id in plantCooldowns.keys.toList()) {
      final current = plantCooldowns[id] ?? 0;
      if (current > 0) plantCooldowns[id] = current - 1;
    }
    if (handCooldownTicks > 0) handCooldownTicks--;
    if (eclipseCooldownTicks > 0) eclipseCooldownTicks--;
    for (int i = 0; i < plantStunTimers.length; i++) {
      if (plantStunTimers[i] > 0) plantStunTimers[i]--;
    }
  }

  bool get _isWindyValley => _flow.isWindyValley;

  bool get _isDiggerOutpost => _flow.isDiggerOutpost;

  bool get _isToxicMarsh => _flow.isToxicMarsh;

  bool get _isClimateCore => _flow.isClimateCore;

  bool get _isEclipseGate => _flow.isEclipseGate;

  bool get _isIceField => _isClimateCore && (gameTick ~/ 30).isEven;

  bool get _isStormField => _isClimateCore && !_isIceField;

  bool _isWindLane(int row) {
    return _isWindyValley && windTicksLeft > 0 && windLane == row;
  }

  void _setupLevelEnvironment() {
    toxicMudCells = {};
    lightningLifespans = List<int>.filled(72, 0);
    plantStunTimers = List<int>.filled(72, 0);

    if (_isToxicMarsh) {
      final rng = Random(widget.level.number * 1009 + DateTime.now().second);
      final targetCount = 4 + rng.nextInt(2);
      while (toxicMudCells.length < targetCount) {
        final row = rng.nextInt(6);
        final col = 3 + rng.nextInt(6);
        toxicMudCells.add(row * 12 + col);
      }
    }
  }

  List<Plant> get _availableShopPlants {
    if (widget.level.allowedPlantIds.isEmpty) return shopPlants;
    return shopPlants
        .where((plant) => widget.level.allowedPlantIds.contains(plant.id))
        .toList();
  }

  bool _isLockedCell(int index) {
    if (widget.level.lockedBackColumns <= 0) return false;
    return index % 12 < widget.level.lockedBackColumns;
  }

  double get _diggerEmergeTriggerCol => _isDiggerOutpost
      ? BalanceConfig.outpostDiggerEmergeTriggerCol
      : BalanceConfig.normalDiggerEmergeTriggerCol;

  double get _diggerEmergeCol => _isDiggerOutpost
      ? BalanceConfig.outpostDiggerEmergeCol
      : BalanceConfig.normalDiggerEmergeCol;

  double _bulletSpeedFor(Bullet bullet) {
    if (!_isWindLane(bullet.row)) return 0.2;
    return bullet.isWind ? 0.24 : 0.1;
  }

  double _windKnockbackFor(Bullet bullet) {
    return _isWindLane(bullet.row) && bullet.isWind ? 0.85 : 0.45;
  }

  void _tickLevelEnvironment() {
    if (!_isWindyValley && !_isClimateCore) return;

    if (_isWindyValley && windTicksLeft > 0) {
      windTicksLeft--;
      return;
    }

    if (_isWindyValley &&
        gameTick > 0 &&
        gameTick % 15 == 0 &&
        tickCount % 20 == 0) {
      windLane = Random().nextInt(6);
      windTicksLeft = 120;
      _addFloatingLabel(windLane, 6, 'GIÓ LỐC!', color: Colors.cyanAccent);
    }
    if (_isClimateCore) {
      for (int i = 0; i < lightningLifespans.length; i++) {
        if (lightningLifespans[i] > 0) lightningLifespans[i]--;
      }

      if (gameTick > 0 && gameTick % 30 == 0 && tickCount % 20 == 0) {
        _addFloatingLabel(
          2,
          6,
          _isIceField ? 'SÂN BĂNG' : 'BÃO SÉT',
          color: _isIceField ? Colors.cyanAccent : Colors.yellowAccent,
          burst: true,
        );
      }

      if (_isStormField && tickCount % 40 == 0) {
        final target = Random().nextInt(72);
        lightningLifespans[target] = 24;
        plantStunTimers[target] = max(plantStunTimers[target], 40);
        final row = target ~/ 12;
        final col = target % 12;
        _addEffectBurst(row, col.toDouble(), Colors.yellowAccent);
        for (final z in zombies) {
          if (z.row == row && z.col.floor().clamp(0, 11) == col) {
            _applyStun(z, 40);
          }
        }
      }
    }
  }

  void _startCooldown(Plant plant) {
    if (!plantCooldownsEnabled) return;
    plantCooldowns[plant.id] = plant.cooldownTicks;
  }

  bool get _isNormalTestLevel =>
      widget.level.environment == LevelEnvironment.basic &&
      widget.level.number == 0;

  void _spawnSunAt(int index, {int value = 25}) {
    sunLifespans[index] = 220;
    sunValues[index] = value;
  }

  bool _isToxicMudCell(int index) {
    return _isToxicMarsh && toxicMudCells.contains(index);
  }

  bool _isPlainBullet(Bullet bullet) {
    return CombatRules.isPlainBullet(bullet);
  }

  bool _collectSunAt(int index) {
    if (index < 0 || index >= sunLifespans.length) return false;
    if (sunLifespans[index] <= 0) return false;
    sun += sunValues[index];
    sunLifespans[index] = 0;
    sunValues[index] = 25;
    GameAudio.playSfx(GameSfx.sunCollect, volume: 0.55);
    return true;
  }

  void _collectSunWhileHolding(int index) {
    if (!isHoldingSunCollect || isPaused) return;
    if (sunLifespans[index] <= 0) return;
    setState(() {
      _collectSunAt(index);
    });
  }

  bool _isSunProducer(Plant plant) {
    return plant.name == 'Sunflower' ||
        plant.name == 'Solar Shooter' ||
        plant.name == 'Twin Sunflower';
  }

  int _sunValueFor(Plant plant) {
    return plant.name == 'Twin Sunflower' ? 50 : 25;
  }

  int _sunIntervalFor(Plant plant) {
    if (!_isSunProducer(plant)) return 0;
    if (plant.name == 'Solar Shooter') return 7;
    return 8;
  }

  void _primeSunTimer(int index) {
    final plant = board[index];
    plantSunTimers[index] = plant != null ? _sunIntervalFor(plant) : 0;
  }

  void _addDamageText(
    Zombie z,
    int amount, {
    DamageTextType type = DamageTextType.normal,
  }) {
    if (amount <= 0) return;
    damageTexts.add(DamageText(z.row, z.col, amount, 24, type: type));
  }

  void _addFloatingLabel(
    int row,
    double col,
    String text, {
    Color color = Colors.yellowAccent,
    bool burst = false,
  }) {
    floatingLabels.add(FloatingLabel(row, col, text, color, 32));
    if (burst) {
      _addEffectBurst(row, col, color);
    }
  }

  void _addEffectBurst(int row, double col, Color color) {
    effectBursts.add(EffectBurst(row, col, color, 24));
  }

  void _showBlocked(Zombie z) {
    if (tickCount % 10 != 0) return;
    _addFloatingLabel(
      z.row,
      z.col,
      'BLOCKED',
      color: Colors.lightGreenAccent,
      burst: true,
    );
  }

  void _showFusionSuccess(int index, Plant fusedPlant) {
    final row = index ~/ 12;
    final col = (index % 12).toDouble();
    GameAudio.playSfx(GameSfx.fusion, volume: 0.82);
    _addEffectBurst(row, col, Colors.amberAccent);
    _addFloatingLabel(
      row,
      col,
      'GHÉP: ${fusedPlant.name}',
      color: Colors.amberAccent,
      burst: true,
    );
  }

  void _playPlantPlaceSfx() {
    GameAudio.playSfx(GameSfx.plantPlace, volume: 0.68);
  }

  void _playPlantPickSfx() {
    GameAudio.playSfx(GameSfx.plantPick, volume: 0.58);
  }

  void _playShovelSfx() {
    GameAudio.playSfx(GameSfx.shovel, volume: 0.68);
  }

  PlantElement? _bulletElement(Bullet bullet) {
    return CombatRules.bulletElement(bullet);
  }

  bool _isElectricImmune(Zombie z) {
    return CombatRules.isElectricImmune(z);
  }

  bool _isPoisonImmune(Zombie z) {
    return CombatRules.isPoisonImmune(z);
  }

  bool _hasShamanShield(Zombie z) {
    return CombatRules.hasShamanShield(z, zombies);
  }

  bool _canApplyControl(Zombie z) {
    return CombatRules.canApplyControl(z, zombies);
  }

  void _applySlow(Zombie z, int ticks) {
    if (_canApplyControl(z)) {
      z.slowDurationTicks = max(z.slowDurationTicks, ticks);
    } else {
      _showBlocked(z);
    }
  }

  void _applyFreeze(Zombie z, int ticks) {
    if (_canApplyControl(z)) {
      z.freezeDurationTicks = max(z.freezeDurationTicks, ticks);
    } else {
      _showBlocked(z);
    }
  }

  void _applyStun(Zombie z, int ticks) {
    if (_canApplyControl(z)) {
      z.stunDurationTicks = max(z.stunDurationTicks, ticks);
    } else {
      _showBlocked(z);
    }
  }

  void _applyPoison(Zombie z, int ticks) {
    if (_canApplyControl(z) && !_isPoisonImmune(z)) {
      z.poisonDurationTicks = max(z.poisonDurationTicks, ticks);
    } else {
      _showBlocked(z);
    }
  }

  void _applyBlind(Zombie z, int ticks) {
    if (_canApplyControl(z)) {
      z.blindTicks = max(z.blindTicks, ticks);
    } else {
      _showBlocked(z);
    }
  }

  void _markElementAndReact(Zombie z, PlantElement element) {
    if (z.reactionCooldownTicks <= 0) {
      for (final existing in z.elementMarks.keys.toList()) {
        if (existing == element || (z.elementMarks[existing] ?? 0) <= 0) {
          continue;
        }
        if (_triggerReaction(z, existing, element)) {
          z.reactionCooldownTicks = BalanceConfig.reactionCooldownTicks;
          z.elementMarks.clear();
          break;
        }
      }
    }
    z.elementMarks[element] = BalanceConfig.elementMarkTicks;
  }

  bool _triggerReaction(Zombie z, PlantElement a, PlantElement b) {
    final definition = ElementalReactionController.find(a, b);
    if (definition == null) return false;
    return _runElementalReaction(z, definition);
  }

  bool _runElementalReaction(Zombie z, ElementalReactionDefinition definition) {
    if (definition.id == ElementalReactionId.eclipse &&
        eclipseCooldownTicks > 0) {
      return false;
    }

    final reaction = definition.balance;
    GameAudio.playReactionSfx(definition.sfxPath);
    _addFloatingLabel(
      z.row,
      z.col,
      definition.label,
      color: definition.color,
      burst: true,
    );

    switch (definition.id) {
      case ElementalReactionId.firestorm:
        for (final target in zombies.where((other) => other.row == z.row)) {
          final dealt = _applyDamage(target, reaction.damage);
          _addDamageText(target, dealt, type: DamageTextType.critical);
          _applyPoison(target, reaction.durationTicks);
        }
        return true;

      case ElementalReactionId.toxicGale:
        for (final target in zombies.where(
          (other) => (other.row - z.row).abs() <= 1,
        )) {
          _applyPoison(target, reaction.durationTicks);
        }
        return true;

      case ElementalReactionId.blizzard:
        final targets = zombies.where(
          (other) => other.row == z.row && other.slowDurationTicks > 0,
        );
        for (final target in targets) {
          _applyFreeze(target, reaction.durationTicks);
        }
        return true;

      case ElementalReactionId.miasma:
        hazards.add(
          FieldHazard(
            z.row,
            z.col,
            FieldHazardType.miasma,
            reaction.durationTicks,
          ),
        );
        return true;

      case ElementalReactionId.overload:
        for (final target in zombies) {
          final dist = sqrt(
            pow(target.row - z.row, 2) + pow(target.col - z.col, 2),
          );
          if (dist <= 1.7) {
            final dealt = _applyDamage(target, reaction.damage);
            _addDamageText(target, dealt, type: DamageTextType.critical);
            target.col = min(12.0, target.col + 0.35);
          }
        }
        return true;

      case ElementalReactionId.superconduct:
        if (z.armor > 0) {
          z.armor = max(0, z.armor ~/ 2);
        }
        return true;

      case ElementalReactionId.frostVenom:
        _applyPoison(z, reaction.durationTicks);
        _applySlow(z, reaction.radiusTicks);
        return true;

      case ElementalReactionId.neuroShock:
        _applyStun(z, reaction.durationTicks);
        return true;

      case ElementalReactionId.decay:
        z.decayCurseTicks = max(z.decayCurseTicks, reaction.durationTicks);
        _applyPoison(z, reaction.radiusTicks);
        return true;

      case ElementalReactionId.voidShock:
        var pulled = 0;
        for (final target in zombies) {
          if (target == z || pulled >= 5) continue;
          final laneDistance = (target.row - z.row).abs();
          final colDistance = (target.col - z.col).abs();
          if (laneDistance <= 1 && colDistance <= 2.8) {
            target.row = z.row;
            target.col += (z.col - target.col) * 0.45;
            _applyStun(target, reaction.durationTicks);
            pulled++;
          }
        }
        _applyStun(z, 12);
        return true;

      case ElementalReactionId.holyFire:
        final dealt = _applyDamage(z, reaction.damage, bypassArmor: true);
        _addDamageText(z, dealt, type: DamageTextType.pierce);
        _healWeakestPlant(max(8, dealt ~/ 2));
        return true;

      case ElementalReactionId.aurora:
        for (final target in zombies.where(
          (other) => other.row == z.row && (other.col - z.col).abs() <= 1.6,
        )) {
          _applyBlind(target, reaction.durationTicks);
          _applySlow(target, reaction.radiusTicks);
        }
        return true;

      case ElementalReactionId.eclipse:
        eclipseCooldownTicks = BalanceConfig.eclipseCooldownTicks;
        for (final target in zombies) {
          target.eclipseSuppressedTicks = max(
            target.eclipseSuppressedTicks,
            reaction.durationTicks,
          );
          target.armor = 0;
        }
        return true;
    }
  }

  void _tickHazards() {
    for (final hazard in hazards) {
      hazard.life--;
      for (final z in zombies) {
        if (z.row != hazard.row) continue;
        final distance = (z.col - hazard.col).abs();

        if (hazard.type == FieldHazardType.miasma) {
          if (distance <= 1.0 && tickCount % 10 == 0) {
            z.hp -= 10;
            _addDamageText(z, 10, type: DamageTextType.poison);
          }
        }

        if (hazard.type == FieldHazardType.cursedMud) {
          if (distance <= 0.75) {
            _applyStun(z, 5);
            _applySlow(z, 20);
            if (tickCount % 10 == 0) {
              z.hp -= 8;
              _addDamageText(z, 8, type: DamageTextType.poison);
            }
          }
        }
      }
    }
    hazards.removeWhere((hazard) => hazard.life <= 0);
  }

  void _tickToxicMudPlants() {
    if (!_isToxicMarsh || tickCount % 10 != 0) return;
    for (final index in toxicMudCells) {
      final plant = board[index];
      if (plant == null) continue;
      plant.hp -= 8;
      _addFloatingLabel(
        index ~/ 12,
        (index % 12).toDouble(),
        '-8',
        color: Colors.purpleAccent,
      );
      if (plant.hp <= 0) {
        board[index] = null;
        plantSunTimers[index] = 0;
        plantStunTimers[index] = 0;
        if (movingPlantIndex == index) movingPlantIndex = null;
      }
    }
  }

  void _healPlantAt(int index, int amount) {
    if (index < 0 || index >= board.length) return;
    final plant = board[index];
    if (plant == null || plant.hp >= plant.maxHp) return;
    final before = plant.hp;
    plant.hp = min(plant.maxHp, plant.hp + amount);
    final healed = plant.hp - before;
    if (healed > 0) {
      _addFloatingLabel(
        index ~/ 12,
        (index % 12).toDouble(),
        '+$healed',
        color: Colors.lightGreenAccent,
      );
    }
  }

  void _healAlliesAround(int centerIndex, int amount) {
    final centerRow = centerIndex ~/ 12;
    final centerCol = centerIndex % 12;
    for (int i = 0; i < board.length; i++) {
      final plant = board[i];
      if (plant == null) continue;
      final row = i ~/ 12;
      final col = i % 12;
      if ((row - centerRow).abs() <= 1 && (col - centerCol).abs() <= 1) {
        _healPlantAt(i, amount);
      }
    }
  }

  void _healWeakestPlant(int amount) {
    var weakestIndex = -1;
    var lowestRatio = 1.0;
    for (int i = 0; i < board.length; i++) {
      final plant = board[i];
      if (plant == null || plant.hp >= plant.maxHp) continue;
      final ratio = plant.hp / plant.maxHp;
      if (ratio < lowestRatio) {
        lowestRatio = ratio;
        weakestIndex = i;
      }
    }
    if (weakestIndex != -1) {
      _healPlantAt(weakestIndex, amount);
    }
  }

  double get _waveProgress => _flow.waveProgress(gameTick);

  String get _waveLabel => _flow.waveLabel(gameTick);

  String get _nextWaveText => _flow.nextWaveText(gameTick);

  int _spawnIntervalForTick() => _flow.spawnIntervalFor(gameTick);

  bool _isNaturalOrLightPlant(Plant plant) {
    return plant.elements.isEmpty ||
        plant.elements.contains(PlantElement.light);
  }

  int _plantShootInterval(Plant plant) {
    if (_isEclipseGate &&
        _isNaturalOrLightPlant(plant) &&
        !plant.elements.contains(PlantElement.dark) &&
        !plant.elements.contains(PlantElement.poison)) {
      return 42;
    }
    return 30;
  }

  int _pickDiggerRow() {
    final rowsWithSun = <int>[];
    for (int i = 0; i < board.length; i++) {
      final plant = board[i];
      if (plant != null && _isSunProducer(plant) && i % 12 <= 3) {
        rowsWithSun.add(i ~/ 12);
      }
    }
    if (rowsWithSun.isEmpty) return Random().nextInt(6);
    rowsWithSun.shuffle();
    return rowsWithSun.first;
  }

  Zombie _createZombie(String spawnType) {
    final row = spawnType == 'Digger'
        ? _pickDiggerRow()
        : spawnType == 'Kamikaze' && windTicksLeft > 0 && windLane >= 0
        ? windLane
        : Random().nextInt(6);
    final zombie = zombieDefinitionFor(spawnType).create(row: row);
    if (zombie.role == ZombieRole.digger) {
      GameAudio.playSfx(GameSfx.zombieSpecial, volume: 0.7);
      _addFloatingLabel(row, 1.2, 'ĐÀO HẦM!', color: Colors.brown);
    } else if (zombie.role == ZombieRole.kamikaze) {
      GameAudio.playSfx(GameSfx.kamikazeFuse, volume: 0.78);
      _addFloatingLabel(row, 11.2, 'BOM!', color: Colors.deepOrangeAccent);
    } else if (zombie.role == ZombieRole.shaman) {
      GameAudio.playSfx(GameSfx.zombieSpecial, volume: 0.7);
      _addFloatingLabel(row, 11.2, 'KHIÊN!', color: Colors.lightGreenAccent);
    }
    return zombie;
  }

  List<String> _buildBudgetedSpawnBatch() {
    return _flow.buildBudgetedSpawnBatch(gameTick);
  }

  Color _hpColor(double ratio) {
    if (ratio > 0.55) return Colors.greenAccent;
    if (ratio > 0.25) return Colors.yellowAccent;
    return Colors.redAccent;
  }

  Color _damageTextColor(DamageText text) {
    switch (text.type) {
      case DamageTextType.critical:
        return Colors.orangeAccent;
      case DamageTextType.poison:
        return Colors.lightGreenAccent;
      case DamageTextType.pierce:
        return Colors.purpleAccent;
      case DamageTextType.heal:
        return Colors.greenAccent;
      case DamageTextType.blocked:
        return Colors.lightGreenAccent;
      case DamageTextType.normal:
        return text.amount >= 30 ? Colors.orangeAccent : Colors.white;
    }
  }

  String _damageTextValue(DamageText text) {
    if (text.type == DamageTextType.heal) return '+${text.amount}';
    if (text.type == DamageTextType.blocked) return 'BLOCKED';
    return '-${text.amount}';
  }

  // --- HÀM HỖ TRỢ: TRỪ MÁU & GIÁP ZOMBIE ---
  int _applyDamage(Zombie z, int rawDamage, {bool bypassArmor = false}) {
    return CombatRules.applyDamage(z, rawDamage, bypassArmor: bypassArmor);
  }

  void _removeDeadZombies({bool removeEscaped = false}) {
    final dead = zombies
        .where((z) => z.hp <= 0 || (removeEscaped && z.col < 0))
        .toList();
    for (final z in dead) {
      if (z.hp <= 0 && z.decayCurseTicks > 0) {
        hazards.add(FieldHazard(z.row, z.col, FieldHazardType.cursedMud, 130));
        _addFloatingLabel(
          z.row,
          z.col,
          'BÙN ĐEN',
          color: Colors.deepPurpleAccent,
        );
      }
    }
    zombies.removeWhere((z) => dead.contains(z));
  }

  void startGameLoop() {
    gameLoop = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (isPaused) return;

      setState(() {
        tickCount++;
        _tickCooldowns();
        for (final text in damageTexts) {
          text.life--;
          text.offsetY += 0.35;
        }
        damageTexts.removeWhere((text) => text.life <= 0);
        for (final label in floatingLabels) {
          label.life--;
          label.offsetY += 0.28;
        }
        floatingLabels.removeWhere((label) => label.life <= 0);
        for (final burst in effectBursts) {
          burst.life--;
        }
        effectBursts.removeWhere((burst) => burst.life <= 0);
        _tickHazards();
        _tickToxicMudPlants();
        _tickLevelEnvironment();

        // 1. ZOMBIE DI CHUYỂN & TRẠNG THÁI
        for (var z in zombies) {
          if (z.reactionCooldownTicks > 0) z.reactionCooldownTicks--;
          if (z.decayCurseTicks > 0) z.decayCurseTicks--;
          if (z.blindTicks > 0) z.blindTicks--;
          if (z.eclipseSuppressedTicks > 0) z.eclipseSuppressedTicks--;
          if (z.diggerWarningTicks > 0) z.diggerWarningTicks--;
          if (z.kamikazeFuseTicks > 0) z.kamikazeFuseTicks--;
          if (z.shamanPulseTicks > 0) {
            z.shamanPulseTicks--;
          } else if (z.role == ZombieRole.shaman) {
            z.shamanPulseTicks = 40;
          }
          if (z.isUnderground && z.col <= _diggerEmergeTriggerCol) {
            z.isUnderground = false;
            z.col = _diggerEmergeCol;
            z.stunDurationTicks = max(z.stunDurationTicks, 28);
            _addFloatingLabel(z.row, z.col, 'TRỒI LÊN', color: Colors.brown);
          }
          if (z.role == ZombieRole.kamikaze && z.kamikazeFuseTicks <= 0) {
            final nextCol = max(0, z.col.floor() - 1);
            final nextIndex = z.row * 12 + nextCol;
            if (nextCol >= 0 && nextCol < 12 && board[nextIndex] != null) {
              z.kamikazeFuseTicks = 35;
              _addFloatingLabel(
                z.row,
                z.col,
                'SẮP NỔ!',
                color: Colors.deepOrangeAccent,
              );
            }
          }
          if (_hasShamanShield(z) && z.eclipseSuppressedTicks <= 0) {
            z.slowDurationTicks = 0;
            z.freezeDurationTicks = 0;
            z.stunDurationTicks = 0;
            z.poisonDurationTicks = 0;
            z.blindTicks = 0;
          }
          for (final element in z.elementMarks.keys.toList()) {
            final next = (z.elementMarks[element] ?? 0) - 1;
            if (next <= 0) {
              z.elementMarks.remove(element);
            } else {
              z.elementMarks[element] = next;
            }
          }

          if (z.isUnderground) {
            z.speed = z.baseSpeed * 1.8;
          } else if (z.freezeDurationTicks > 0 || z.stunDurationTicks > 0) {
            if (z.freezeDurationTicks > 0) z.freezeDurationTicks--;
            if (z.stunDurationTicks > 0) z.stunDurationTicks--;
            z.speed = 0;
          } else if (z.slowDurationTicks > 0) {
            z.slowDurationTicks--;
            z.speed = z.baseSpeed * 0.4;
          } else {
            z.speed = z.baseSpeed;
          }
          if (_isWindLane(z.row)) {
            z.speed *= z.role == ZombieRole.kamikaze ? 1.55 : 1.22;
          }
          if (_isClimateCore && _isIceField) {
            z.speed *= z.role == ZombieRole.kamikaze ? 1.7 : 1.5;
          }

          if (z.poisonDurationTicks > 0) {
            z.poisonDurationTicks--;
            if (tickCount % 10 == 0) {
              z.hp -= 12;
              _addDamageText(z, 12, type: DamageTextType.poison);
            } // Máu độc trừ thẳng HP, xuyên Giáp
          }

          int currentCol = z.col.toInt();
          int cellIndex = z.row * 12 + currentCol;
          bool hasPlant =
              (currentCol >= 0 && currentCol < 12 && board[cellIndex] != null);
          if (!hasPlant || z.isUnderground) z.col -= z.speed;
        }
        _removeDeadZombies(removeEscaped: true);

        // 2. ĐẠN BAY & VA CHẠM NGUYÊN TỐ
        List<Bullet> bulletsToRemove = [];
        List<Zombie> zombiesToRemove = [];

        for (var b in bullets) {
          b.col += _bulletSpeedFor(b);
          int bulletCurrentCol = b.col.toInt();
          if (bulletCurrentCol >= 0 && bulletCurrentCol < 12) {
            int cellIndex = b.row * 12 + bulletCurrentCol;
            final plantOnWay = board[cellIndex];

            if (_isToxicMudCell(cellIndex) && _isPlainBullet(b)) {
              b.isPoison = true;
              b.icon = '☣️';
              b.damage = max(8, (b.damage * 0.85).round());
              if (tickCount % 15 == 0) {
                _addFloatingLabel(
                  b.row,
                  bulletCurrentCol.toDouble(),
                  'TẨM ĐỘC',
                  color: Colors.purpleAccent,
                );
              }
            }

            // SỬA LỖI ĐÂY NÈ: Chỉ xử lý Cỏ thành Lửa, Băng thành Cỏ.
            if (plantOnWay != null &&
                plantOnWay.elements.contains(PlantElement.fire)) {
              if (b.isIce) {
                b.isIce = false;
                b.isFire = false;
                b.icon =
                    '🟢 '; // Cấp một khoảng trắng tàng hình để nhịp sau không bị bắt lỗi thành đạn lửa
                b.damage = 20;
              } else if (b.icon.trim() == '🟢') {
                b.icon = '🔥';
                b.isFire = true;
                b.damage = b.damage * 2;
              }
              // Các đạn khác (⚡, 🧪) sẽ đi xuyên qua luôn!
            }
          }

          for (var z in zombies) {
            if (b.row == z.row &&
                b.col >= z.col &&
                !z.isUnderground &&
                !zombiesToRemove.contains(z)) {
              int actualDamage = CombatRules.damageAfterImmunityRules(b, z);

              // Nếu là đạn thường (kể cả đạn rã đông có dấu cách), kiểm tra kháng đạn của Door Zombie
              if (b.icon.trim() == '🟢' &&
                  !b.isIce &&
                  !b.isElectric &&
                  !b.isPoison) {
                actualDamage = (actualDamage * (1.0 - z.damageReductionNormal))
                    .toInt();
              }
              // Kiểm tra miễn nhiễm Điện / Độc
              if (b.isElectric && _isElectricImmune(z)) actualDamage = 0;
              if (b.isPoison && _isPoisonImmune(z)) actualDamage = 0;

              // Trừ Giáp / Máu
              if (actualDamage > 0) {
                final dealt = _applyDamage(z, actualDamage);
                _addDamageText(
                  z,
                  dealt,
                  type: b.isPoison
                      ? DamageTextType.poison
                      : b.isFire
                      ? DamageTextType.critical
                      : DamageTextType.normal,
                );
              }

              // Áp dụng hiệu ứng
              if (b.isIce) _applySlow(z, 60);
              if (b.isPoison && !_isPoisonImmune(z)) {
                _applyPoison(z, 100);
              }
              if (b.isWind && _canApplyControl(z)) {
                z.col = min(12.0, z.col + _windKnockbackFor(b));
              }
              if (b.isDark && b.sourceIndex != null && actualDamage > 0) {
                _healPlantAt(b.sourceIndex!, max(4, actualDamage ~/ 2));
              }
              if (b.isLight) {
                if (b.sourceIndex != null) {
                  _healAlliesAround(b.sourceIndex!, 18);
                }
                if (Random().nextDouble() < 0.2) {
                  final sunIndex = z.row * 12 + z.col.floor().clamp(0, 11);
                  _spawnSunAt(sunIndex, value: 25);
                }
              }
              final element = _bulletElement(b);
              if (element != null) {
                _markElementAndReact(z, element);
              }

              // Phản ứng Điện
              if (b.isElectric && !_isElectricImmune(z)) {
                for (var otherZ in zombies) {
                  if (otherZ != z &&
                      !zombiesToRemove.contains(otherZ) &&
                      !_isElectricImmune(otherZ)) {
                    double dist = sqrt(
                      pow(otherZ.row - z.row, 2) + pow(otherZ.col - z.col, 2),
                    );
                    if (dist <= 1.5) {
                      final chainDamage = _applyDamage(otherZ, b.damage ~/ 2);
                      _addDamageText(
                        otherZ,
                        chainDamage,
                        type: DamageTextType.critical,
                      );
                      if (otherZ.hp <= 0) zombiesToRemove.add(otherZ);
                    }
                  }
                }
              }

              bulletsToRemove.add(b);
              if (z.hp <= 0) zombiesToRemove.add(z);
              break;
            }
          }
        }
        bullets.removeWhere((b) => b.col > 12 || bulletsToRemove.contains(b));
        for (final z in zombiesToRemove) {
          z.hp = min(z.hp, 0);
        }
        _removeDeadZombies();

        // 3. SUN RỤNG
        for (int i = 0; i < sunLifespans.length; i++) {
          if (sunLifespans[i] > 0) sunLifespans[i]--;
          if (sunLifespans[i] == 0) sunValues[i] = 25;
        }

        // 4. CÂY XẢ ĐẠN
        if (tickCount >= 0) {
          for (int i = 0; i < board.length; i++) {
            final plant = board[i];
            if (plant != null &&
                plant.attack > 0 &&
                i != movingPlantIndex &&
                plantStunTimers[i] <= 0 &&
                tickCount % _plantShootInterval(plant) == 0) {
              int r = i ~/ 12;
              int c = i % 12;
              if (hasZombieInRow(r, c)) {
                if (plant.name == 'Double Pea') {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🟢',
                      plant.attack,
                      sourceIndex: i,
                    ),
                  );
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.2,
                      '🟢',
                      plant.attack,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.ice)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '❄️',
                      plant.attack,
                      isIce: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.fire)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🔥',
                      plant.attack,
                      isFire: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.electric)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '⚡',
                      plant.attack,
                      isElectric: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.poison)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🧪',
                      plant.attack,
                      isPoison: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.wind)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🌪️',
                      plant.attack,
                      isWind: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.dark)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🌑',
                      plant.attack,
                      isDark: true,
                      sourceIndex: i,
                    ),
                  );
                } else if (plant.elements.contains(PlantElement.light)) {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '☀️',
                      plant.attack,
                      isLight: true,
                      sourceIndex: i,
                    ),
                  );
                } else {
                  bullets.add(
                    Bullet(
                      r,
                      c.toDouble() + 0.5,
                      '🟢',
                      plant.attack,
                      sourceIndex: i,
                    ),
                  );
                }
              }
            }
          }
        }

        // 5. ZOMBIE CẮN VÀ HỆ THỐNG SPAWN WAVE
        if (tickCount % 20 == 0) {
          gameTick++;

          for (var z in zombies) {
            if (z.freezeDurationTicks > 0 || z.stunDurationTicks > 0) {
              continue;
            }
            int currentCol = z.col.toInt();
            int cellIndex = z.row * 12 + currentCol;
            if (currentCol >= 0 &&
                currentCol < 12 &&
                board[cellIndex] != null) {
              if (z.role == ZombieRole.kamikaze) {
                GameAudio.playSfx(GameSfx.kamikazeExplode, volume: 0.9);
                board[cellIndex] = null;
                plantSunTimers[cellIndex] = 0;
                if (movingPlantIndex == cellIndex) movingPlantIndex = null;
                z.hp = 0;
                _addFloatingLabel(
                  z.row,
                  z.col,
                  'BÙM!',
                  color: Colors.deepOrangeAccent,
                );
              } else {
                final biteMissed =
                    z.blindTicks > 0 && Random().nextDouble() < 0.5;
                if (biteMissed) {
                  _addFloatingLabel(
                    z.row,
                    z.col,
                    'TRƯỢT',
                    color: Colors.lightBlueAccent,
                  );
                } else {
                  board[cellIndex]!.hp -= z.attack;
                }
                if (board[cellIndex]!.elements.contains(
                      PlantElement.electric,
                    ) &&
                    !_isElectricImmune(z)) {
                  _applyDamage(z, 20);
                }
                if (board[cellIndex]!.elements.contains(PlantElement.poison)) {
                  _applyPoison(z, 160);
                }

                if (board[cellIndex]!.hp <= 0) {
                  board[cellIndex] = null;
                  plantSunTimers[cellIndex] = 0;
                  if (movingPlantIndex == cellIndex) movingPlantIndex = null;
                }
              }
            }
          }
          _removeDeadZombies();

          for (int i = 0; i < board.length; i++) {
            final plant = board[i];
            if (plant == null || !_isSunProducer(plant)) {
              plantSunTimers[i] = 0;
              continue;
            }

            if (plantSunTimers[i] <= 0) {
              plantSunTimers[i] = _sunIntervalFor(plant);
            }

            plantSunTimers[i]--;
            if (plantSunTimers[i] <= 0) {
              _spawnSunAt(i, value: _sunValueFor(plant));
              plantSunTimers[i] = _sunIntervalFor(plant);
            }
          }
          if (gameTick % 8 == 0) {
            List<int> emptyCells = [];
            for (int i = 0; i < board.length; i++) {
              if (board[i] == null &&
                  sunLifespans[i] == 0 &&
                  !_isLockedCell(i)) {
                emptyCells.add(i);
              }
            }
            if (emptyCells.isNotEmpty) {
              emptyCells.shuffle();
              _spawnSunAt(emptyCells.first);
            }
          }

          final spawnInterval = _spawnIntervalForTick();
          if (gameTick % spawnInterval == 0) {
            final spawnBatch = _buildBudgetedSpawnBatch();

            for (final spawnType in spawnBatch) {
              zombies.add(_createZombie(spawnType));
            }
          }
        }
      });
    });
  }

  void selectTool(CursorMode mode) {
    if (isPaused) return;
    if (mode == CursorMode.hand && handCooldownTicks > 0) return;
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    setState(() {
      currentMode = currentMode == mode ? CursorMode.none : mode;
      selectedPlant = null;
      movingPlantIndex = null;
    });
  }

  void selectPlantFromShop(Plant plant) {
    if (isPaused) return;
    if (plantCooldownsEnabled && (plantCooldowns[plant.id] ?? 0) > 0) return;
    GameAudio.playSfx(GameSfx.plantPick, volume: 0.5);
    setState(() {
      selectedPlant = (selectedPlant == plant) ? null : plant;
      if (selectedPlant != null) {
        currentMode = CursorMode.none;
        movingPlantIndex = null;
      }
    });
  }

  void togglePlantCooldowns() {
    if (!_isNormalTestLevel) return;
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    setState(() {
      plantCooldownsEnabled = !plantCooldownsEnabled;
      if (!plantCooldownsEnabled) {
        plantCooldowns = {for (final plant in shopPlants) plant.id: 0};
      }
    });
  }

  void onCellTapped(int index) {
    if (isPaused) return;

    setState(() {
      if (skipTapAfterSunCollectIndex == index) {
        skipTapAfterSunCollectIndex = null;
        return;
      }
      skipTapAfterSunCollectIndex = null;

      if (_collectSunAt(index)) {
        return;
      }

      if (_isLockedCell(index)) {
        _addFloatingLabel(
          index ~/ 12,
          (index % 12).toDouble(),
          'ĐÁ CỨNG',
          color: Colors.grey,
        );
        return;
      }

      if (currentMode == CursorMode.shovel) {
        if (board[index] != null) {
          _playShovelSfx();
          board[index] = null;
          plantSunTimers[index] = 0;
          currentMode = CursorMode.none;
        }
        return;
      }

      if (selectedPlant != null) {
        if (board[index] == null) {
          if (sun >= selectedPlant!.cost) {
            sun -= selectedPlant!.cost;
            _startCooldown(selectedPlant!);
            board[index] = clonePlant(selectedPlant!);
            _primeSunTimer(index);
            selectedPlant = null;
            _playPlantPlaceSfx();
          }
        } else {
          Plant? fusedPlant = checkFusionRecipe(selectedPlant!, board[index]!);
          if (fusedPlant != null && sun >= selectedPlant!.cost) {
            sun -= selectedPlant!.cost;
            _startCooldown(selectedPlant!);
            board[index] = clonePlant(fusedPlant);
            _primeSunTimer(index);
            selectedPlant = null;
            _showFusionSuccess(index, fusedPlant);
          }
        }
        return;
      }

      if (currentMode == CursorMode.hand && selectedPlant == null) {
        if (movingPlantIndex != null) {
          if (index == movingPlantIndex) {
            movingPlantIndex = null;
          } else if (board[index] == null) {
            board[index] = board[movingPlantIndex!];
            board[movingPlantIndex!] = null;
            plantSunTimers[index] = plantSunTimers[movingPlantIndex!];
            plantSunTimers[movingPlantIndex!] = 0;
            _playPlantPlaceSfx();
            handCooldownTicks = 60;
            currentMode = CursorMode.none;
            movingPlantIndex = null;
          } else {
            final movingPlant = board[movingPlantIndex!];
            final targetPlant = board[index];
            final fusedPlant = movingPlant != null && targetPlant != null
                ? checkFusionRecipe(movingPlant, targetPlant)
                : null;

            if (fusedPlant != null) {
              board[index] = clonePlant(fusedPlant);
              board[movingPlantIndex!] = null;
              plantSunTimers[movingPlantIndex!] = 0;
              _primeSunTimer(index);
              _showFusionSuccess(index, fusedPlant);
              handCooldownTicks = 60;
              currentMode = CursorMode.none;
              movingPlantIndex = null;
            } else {
              movingPlantIndex = index;
              _playPlantPickSfx();
            }
          }
        } else {
          if (board[index] != null) {
            movingPlantIndex = index;
            _playPlantPickSfx();
          }
        }
      }
    });
  }

  void resetGame() {
    final cooldownPreference = plantCooldownsEnabled;
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    GameAudio.playLevelMusic(widget.level);

    setState(() {
      sun = 600;
      selectedPlant = null;
      currentMode = CursorMode.none;
      plantCooldownsEnabled = cooldownPreference;
      isHoldingSunCollect = false;
      skipTapAfterSunCollectIndex = null;
      handCooldownTicks = 0;
      isPaused = false;
      movingPlantIndex = null;
      board = List<Plant?>.filled(72, null);
      sunLifespans = List<int>.filled(72, 0);
      sunValues = List<int>.filled(72, 25);
      plantSunTimers = List<int>.filled(72, 0);
      plantStunTimers = List<int>.filled(72, 0);
      lightningLifespans = List<int>.filled(72, 0);
      toxicMudCells = {};
      bullets.clear();
      damageTexts.clear();
      floatingLabels.clear();
      effectBursts.clear();
      hazards.clear();
      zombies.clear();
      plantCooldowns = {for (final plant in shopPlants) plant.id: 0};
      tickCount = 0;
      gameTick = 0;
      eclipseCooldownTicks = 0;
      windLane = -1;
      windTicksLeft = 0;
      _setupLevelEnvironment();
    });
  }

  void exitGame() {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    GameAudio.playMenuMusic();

    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  void togglePause() {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    setState(() {
      isPaused = !isPaused;
      if (isPaused) {
        isHoldingSunCollect = false;
        skipTapAfterSunCollectIndex = null;
        movingPlantIndex = null;
      }
    });
  }

  void _showAudioSettings() {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    showDialog(
      context: context,
      builder: (context) => const AudioSettingsDialog(),
    );
  }

  Widget _buildPauseOverlay() {
    return PauseOverlay(
      onResume: togglePause,
      onReset: resetGame,
      onExit: exitGame,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown[400],
      appBar: BattleTopBar(
        sun: sun,
        currentMode: selectedPlant == null ? currentMode : CursorMode.none,
        isPaused: isPaused,
        handCooldownTicks: handCooldownTicks,
        showCooldownToggle: _isNormalTestLevel,
        cooldownsEnabled: plantCooldownsEnabled,
        waveProgress: _waveProgress,
        waveLabel: _waveLabel,
        nextWaveText: _nextWaveText,
        onToolSelected: selectTool,
        onRecipePressed: _showRecipeBook,
        onSettingsPressed: _showAudioSettings,
        onPausePressed: togglePause,
        onToggleCooldowns: togglePlantCooldowns,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 900;
          return Row(
            children: [
              ShopSidebar(
                sun: sun,
                selectedPlant: selectedPlant,
                plants: _availableShopPlants,
                cooldowns: plantCooldowns,
                onPlantSelected: selectPlantFromShop,
              ),
              Container(width: 4, color: Colors.brown[900]),
              Expanded(child: buildYard(padding: compact ? 12 : 32)),
            ],
          );
        },
      ),
    );
  }

  Widget buildYard({double padding = 32}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: AspectRatio(
          aspectRatio: 12 / 6,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellW = constraints.maxWidth / 12;
              final cellH = constraints.maxHeight / 6;

              return Stack(
                children: [
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 72,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 12,
                          crossAxisSpacing: 1,
                          mainAxisSpacing: 1,
                        ),
                    itemBuilder: (context, index) {
                      int row = index ~/ 12;
                      int col = index % 12;
                      bool isDarkGreen = (row + col) % 2 == 0;
                      final plant = board[index];
                      final sunLife = sunLifespans[index];
                      final isLocked = _isLockedCell(index);
                      bool isBlinking = sunLife > 0 && sunLife < 60;
                      bool showSun = true;
                      if (isBlinking) {
                        showSun = (tickCount % 10) > 4;
                      }

                      bool isMovingThis = (movingPlantIndex == index);

                      return MouseRegion(
                        onEnter: (_) => _collectSunWhileHolding(index),
                        child: Listener(
                          onPointerDown: (_) {
                            isHoldingSunCollect = true;
                            if (sunLifespans[index] > 0) {
                              setState(() {
                                if (_collectSunAt(index)) {
                                  skipTapAfterSunCollectIndex = index;
                                }
                              });
                            }
                          },
                          onPointerUp: (_) {
                            isHoldingSunCollect = false;
                          },
                          onPointerCancel: (_) {
                            isHoldingSunCollect = false;
                          },
                          child: GestureDetector(
                            onTap: () => onCellTapped(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: currentMode == CursorMode.shovel
                                    ? Colors.red.withAlpha(25)
                                    : Colors.transparent,
                                border: isMovingThis
                                    ? Border.all(
                                        color: Colors.yellowAccent,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isLocked
                                      ? const Color(0xFF5F5F5F)
                                      : isDarkGreen
                                      ? Colors.green[600]
                                      : Colors.green[500],
                                  border: Border.all(
                                    color: isLocked
                                        ? const Color(0xFF3D332F)
                                        : Colors.green[800]!,
                                    width: isLocked ? 1.2 : 0.5,
                                  ),
                                ),
                                child: Center(
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (isLocked)
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: const Color(0x663B2F2A),
                                                border: Border.all(
                                                  color: Colors.black26,
                                                ),
                                              ),
                                              child: const Center(
                                                child: Text(
                                                  '🪨',
                                                  style: TextStyle(
                                                    fontSize: 28,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (_isToxicMudCell(index))
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: Colors.purpleAccent
                                                    .withAlpha(78),
                                                border: Border.all(
                                                  color: Colors.purpleAccent
                                                      .withAlpha(150),
                                                  width: 1.4,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.purpleAccent
                                                        .withAlpha(75),
                                                    blurRadius: 10,
                                                    spreadRadius: 1,
                                                  ),
                                                ],
                                              ),
                                              child: const Center(
                                                child: Text(
                                                  '☣️',
                                                  style: TextStyle(
                                                    fontSize: 24,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (lightningLifespans[index] > 0)
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: Colors.yellowAccent
                                                    .withAlpha(
                                                      (tickCount % 8) < 4
                                                          ? 105
                                                          : 45,
                                                    ),
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                              ),
                                              child: const Center(
                                                child: Text(
                                                  '⚡',
                                                  style: TextStyle(
                                                    fontSize: 28,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.white,
                                                        blurRadius: 8,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (plant != null) ...[
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          margin: EdgeInsets.only(
                                            bottom: isMovingThis ? 10 : 0,
                                          ),
                                          child: Opacity(
                                            opacity: isMovingThis ? 0.6 : 1.0,
                                            child: BoardIcon(icon: plant.icon),
                                          ),
                                        ),
                                        if (plantStunTimers[index] > 0)
                                          Positioned(
                                            top: 4,
                                            child: Text(
                                              '⚡ ${(plantStunTimers[index] / 20).ceil()}s',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                                shadows: [
                                                  Shadow(
                                                    color: Colors.black,
                                                    offset: Offset(1, 1),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        if (plant.hp < plant.maxHp)
                                          Positioned(
                                            bottom: 2,
                                            child: Container(
                                              width: 30,
                                              height: 4,
                                              color: Colors.grey[800],
                                              alignment: Alignment.centerLeft,
                                              child: Container(
                                                width:
                                                    30 *
                                                    (plant.hp / plant.maxHp),
                                                height: 4,
                                                color: _hpColor(
                                                  plant.hp / plant.maxHp,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                      if (sunLife > 0 && showSun)
                                        SizedBox(
                                          width: cellW * 0.76,
                                          height: cellH * 0.76,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  '☀️',
                                                  style: TextStyle(
                                                    fontSize: 34,
                                                    shadows: [
                                                      Shadow(
                                                        blurRadius: 10,
                                                        color: Colors.orange,
                                                        offset: Offset(0, 0),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  '+${sunValues[index]}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w900,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black,
                                                        offset: Offset(1, 1),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  if (windTicksLeft > 0 && windLane >= 0)
                    Positioned(
                      left: 0,
                      top: windLane * cellH,
                      width: constraints.maxWidth,
                      height: cellH,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.cyanAccent.withAlpha(36),
                            border: Border.symmetric(
                              horizontal: BorderSide(
                                color: Colors.cyanAccent.withAlpha(120),
                                width: 2,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.cyanAccent.withAlpha(50),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Text(
                                '🌪️ GIÓ LỐC',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(230),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  ...zombies
                      .where(
                        (z) =>
                            z.role == ZombieRole.digger &&
                            z.isUnderground &&
                            z.diggerWarningTicks > 0,
                      )
                      .map(
                        (z) => Positioned(
                          left: 0,
                          top: z.row * cellH,
                          width: constraints.maxWidth,
                          height: cellH,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.brown.withAlpha(38),
                                border: Border.symmetric(
                                  horizontal: BorderSide(
                                    color: Colors.orangeAccent.withAlpha(
                                      (tickCount % 12) < 6 ? 170 : 80,
                                    ),
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: Text(
                                    '⚠️ ĐƯỜNG HẦM',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black,
                                          offset: Offset(2, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                  ...bullets.map(
                    (b) => Positioned(
                      left: b.col * cellW,
                      top: b.row * cellH + (cellH / 4),
                      child: Text(b.icon, style: const TextStyle(fontSize: 16)),
                    ),
                  ),

                  ...hazards.map((hazard) {
                    final isMud = hazard.type == FieldHazardType.cursedMud;
                    final color = isMud
                        ? Colors.deepPurpleAccent
                        : Colors.greenAccent;
                    return Positioned(
                      left: (hazard.col - 0.5) * cellW,
                      top: hazard.row * cellH,
                      width: cellW * 2,
                      height: cellH,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: color.withAlpha(isMud ? 65 : 45),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: color.withAlpha(70),
                                blurRadius: 18,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              isMud ? '🌑' : '☣️',
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  ...zombies.map(
                    (z) => Positioned(
                      left: z.col * cellW,
                      top: z.row * cellH,
                      width: cellW,
                      height: cellH,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          if (z.role == ZombieRole.shaman)
                            Positioned(
                              width: cellW * 2.7,
                              height: cellH * 2.7,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.lightGreenAccent.withAlpha(
                                      z.shamanPulseTicks > 20 ? 26 : 45,
                                    ),
                                    border: Border.all(
                                      color: Colors.lightGreenAccent.withAlpha(
                                        z.shamanPulseTicks > 20 ? 90 : 155,
                                      ),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (z.role == ZombieRole.kamikaze)
                            Positioned(
                              width: cellW * 1.18,
                              height: cellH * 1.18,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.deepOrangeAccent.withAlpha(
                                      z.kamikazeFuseTicks > 0 &&
                                              z.kamikazeFuseTicks <= 35
                                          ? ((tickCount % 8) < 4 ? 55 : 18)
                                          : 12,
                                    ),
                                    border: Border.all(
                                      color: Colors.deepOrangeAccent.withAlpha(
                                        z.kamikazeFuseTicks > 0 &&
                                                z.kamikazeFuseTicks <= 35
                                            ? 210
                                            : 100,
                                      ),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Opacity(
                            opacity: z.isUnderground ? 0.75 : 1,
                            child: BoardIcon(
                              icon: z.isUnderground ? '🕳️' : z.icon,
                            ),
                          ),
                          if (z.role == ZombieRole.kamikaze &&
                              z.kamikazeFuseTicks > 0 &&
                              z.kamikazeFuseTicks <= 35)
                            Positioned(
                              top: -32,
                              child: Text(
                                '💣 ${(z.kamikazeFuseTicks / 20).ceil()}s',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  shadows: [
                                    Shadow(
                                      color: Colors.redAccent,
                                      blurRadius: 7,
                                    ),
                                    Shadow(
                                      color: Colors.black,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (_hasShamanShield(z))
                            const Positioned(
                              top: -28,
                              child: Text(
                                '🛡️',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.lightGreenAccent,
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          if (z.slowDurationTicks > 0)
                            const Positioned(
                              top: -14,
                              left: -6,
                              child: Text(
                                '❄️',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.blueAccent,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.poisonDurationTicks > 0)
                            const Positioned(
                              top: -14,
                              right: -6,
                              child: Text(
                                '🧪',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.purpleAccent,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.freezeDurationTicks > 0)
                            const Positioned(
                              bottom: -8,
                              left: -6,
                              child: Text(
                                '🧊',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.cyanAccent,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.stunDurationTicks > 0)
                            const Positioned(
                              bottom: -8,
                              right: -6,
                              child: Text(
                                '💫',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.yellowAccent,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.decayCurseTicks > 0)
                            const Positioned(
                              top: -28,
                              left: -8,
                              child: Text(
                                '🌑',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.deepPurpleAccent,
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.blindTicks > 0)
                            const Positioned(
                              top: -28,
                              right: -8,
                              child: Text(
                                '✨',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      color: Colors.cyanAccent,
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (z.eclipseSuppressedTicks > 0)
                            const Positioned(
                              bottom: -22,
                              child: Text(
                                '🌘',
                                style: TextStyle(
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(color: Colors.white, blurRadius: 5),
                                  ],
                                ),
                              ),
                            ),

                          if (z.armor > 0)
                            Positioned(
                              top: -6,
                              child: Container(
                                width: 30,
                                height: 4,
                                color: Colors.grey[800],
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: 30 * (z.armor / z.maxArmor),
                                  height: 4,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ),

                          if (z.hp < z.maxHp)
                            Positioned(
                              top: -2,
                              child: Container(
                                width: 30,
                                height: 4,
                                color: Colors.grey[800],
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: 30 * (z.hp / z.maxHp),
                                  height: 4,
                                  color: _hpColor(z.hp / z.maxHp),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  ...effectBursts.map((burst) {
                    final progress = 1 - (burst.life / burst.maxLife);
                    final size = cellW * (0.55 + progress * 1.7);
                    return Positioned(
                      left: burst.col * cellW + cellW / 2 - size / 2,
                      top: burst.row * cellH + cellH / 2 - size / 2,
                      width: size,
                      height: size,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: burst.color.withAlpha(
                              (65 * (1 - progress)).round().clamp(0, 65),
                            ),
                            border: Border.all(
                              color: burst.color.withAlpha(
                                (210 * (1 - progress)).round().clamp(0, 210),
                              ),
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  ...damageTexts.map(
                    (text) => Positioned(
                      left: text.col * cellW,
                      top: text.row * cellH - text.offsetY,
                      width: cellW,
                      child: Center(
                        child: Text(
                          _damageTextValue(text),
                          style: TextStyle(
                            color: _damageTextColor(text),
                            fontSize:
                                text.amount >= 30 ||
                                    text.type == DamageTextType.critical
                                ? 18
                                : 15,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(color: Colors.black, offset: Offset(2, 2)),
                              Shadow(color: Colors.redAccent, blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  ...floatingLabels.map(
                    (label) => Positioned(
                      left: label.col * cellW - cellW,
                      top: label.row * cellH - label.offsetY - 12,
                      width: cellW * 3,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label.text,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: label.color,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              shadows: const [
                                Shadow(
                                  color: Colors.black,
                                  offset: Offset(2, 2),
                                ),
                                Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (isPaused) _buildPauseOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showRecipeBook() {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.sizeOf(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: size.height * 0.82,
            ),
            child: const RecipeBoard(width: 420),
          ),
        );
      },
    );
  }
}
