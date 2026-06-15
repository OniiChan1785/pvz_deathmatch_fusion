import 'game_audio_stub.dart'
    if (dart.library.html) 'game_audio_web.dart'
    as platform;
import '../models/level_config.dart';

abstract final class AudioTracks {
  static const menu = 'assets/audio/bgm/menu_loop.mp3';
  static const levelSelect = 'assets/audio/bgm/level_1_windy_valley.mp3';
  static const battle = 'assets/audio/bgm/battle_loop.mp3';
  static const windyValley = 'assets/audio/bgm/level_1_windy_valley.mp3';
  static const diggerOutpost = 'assets/audio/bgm/level_2_digger_outpost.mp3';
  static const toxicMarsh = 'assets/audio/bgm/level_3_toxic_marsh.mp3';
  static const climateCore = 'assets/audio/bgm/level_4_climate_core.mp3';
  static const eclipseGate = 'assets/audio/bgm/level_5_eclipse_gate.mp3';

  static String forEnvironment(LevelEnvironment environment) {
    switch (environment) {
      case LevelEnvironment.windyValley:
        return windyValley;
      case LevelEnvironment.diggerOutpost:
        return diggerOutpost;
      case LevelEnvironment.toxicMarsh:
        return toxicMarsh;
      case LevelEnvironment.climateCore:
        return climateCore;
      case LevelEnvironment.eclipseGate:
        return eclipseGate;
      case LevelEnvironment.basic:
        return battle;
    }
  }
}

abstract final class GameSfx {
  static const uiClick = 'assets/audio/sfx/ui_click.wav';
  static const sunCollect = 'assets/audio/sfx/sun_collect.wav';
  static const fusion = 'assets/audio/sfx/fusion.wav';
  static const plantPlace = 'assets/audio/sfx/plant_place.wav';
  static const plantPick = 'assets/audio/sfx/plant_pick.wav';
  static const shovel = 'assets/audio/sfx/shovel.wav';
  static const zombieSpecial = 'assets/audio/sfx/zombie_special.wav';
  static const kamikazeFuse = 'assets/audio/sfx/kamikaze_fuse.wav';
  static const kamikazeExplode = 'assets/audio/sfx/kamikaze_explode.wav';
  static const reactionGeneric = 'assets/audio/sfx/reaction_generic.wav';
  static const reactionFire = 'assets/audio/sfx/reaction_fire.wav';
  static const reactionIce = 'assets/audio/sfx/reaction_ice.wav';
  static const reactionElectric = 'assets/audio/sfx/reaction_electric.wav';
  static const reactionPoison = 'assets/audio/sfx/reaction_poison.wav';
  static const reactionWind = 'assets/audio/sfx/reaction_wind.wav';
  static const reactionDark = 'assets/audio/sfx/reaction_dark.wav';
  static const reactionLight = 'assets/audio/sfx/reaction_light.wav';
}

abstract final class GameAudio {
  static final platform.GameAudioPlatform _audio = platform.GameAudioPlatform();

  static bool get isMuted => _audio.isMuted;
  static double get bgmVolume => _audio.bgmVolume;
  static double get sfxVolume => _audio.sfxVolume;

  static Future<void> playMenuMusic() =>
      _audio.playBgm(AudioTracks.menu, volume: 0.34);

  static Future<void> playLevelSelectMusic() =>
      _audio.playBgm(AudioTracks.levelSelect, volume: 0.26);

  static Future<void> playBattleMusic() =>
      _audio.playBgm(AudioTracks.battle, volume: 0.32);

  static Future<void> playLevelMusic(LevelConfig level) => _audio.playBgm(
    AudioTracks.forEnvironment(level.environment),
    fallbackPath: AudioTracks.battle,
    volume: 0.32,
  );

  static void stopMusic() {
    _audio.stopBgm();
  }

  static void toggleMuted() {
    _audio.setMuted(!_audio.isMuted);
  }

  static void setBgmVolume(double volume) {
    _audio.setBgmVolume(volume);
  }

  static void setSfxVolume(double volume) {
    _audio.setSfxVolume(volume);
  }

  static void playSfx(String path, {double volume = 0.72}) {
    _audio.playSfx(path, volume: volume);
  }

  static void playReactionSfx(String path) {
    _audio.playSfx(path, volume: 0.78);
  }
}
