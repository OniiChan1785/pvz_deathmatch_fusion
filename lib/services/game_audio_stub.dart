import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

class GameAudioPlatform {
  final AudioPlayer _bgm = AudioPlayer(playerId: 'pvz_bgm');
  final Set<AudioPlayer> _activeSfxPlayers = <AudioPlayer>{};
  bool _muted = false;
  String? _currentBgmPath;
  double _currentBaseBgmVolume = 1;
  double _bgmVolume = 1;
  double _sfxVolume = 1;

  bool get isMuted => _muted;
  double get bgmVolume => _bgmVolume;
  double get sfxVolume => _sfxVolume;

  Future<void> playBgm(
    String path, {
    String? fallbackPath,
    double volume = 1,
  }) async {
    _currentBgmPath = path;
    _currentBaseBgmVolume = volume.clamp(0.0, 1.0);
    if (_muted) return;

    await _playBgmAsset(path, fallbackPath: fallbackPath);
  }

  void stopBgm() {
    _currentBgmPath = null;
    unawaited(_bgm.stop());
  }

  void setMuted(bool muted) {
    _muted = muted;
    if (muted) {
      unawaited(_bgm.pause());
    } else if (_currentBgmPath != null) {
      unawaited(_playBgmAsset(_currentBgmPath!));
    }
  }

  void setBgmVolume(double volume) {
    _bgmVolume = volume.clamp(0.0, 1.0);
    unawaited(_bgm.setVolume(_effectiveBgmVolume));
  }

  void setSfxVolume(double volume) {
    _sfxVolume = volume.clamp(0.0, 1.0);
  }

  void playSfx(String path, {double volume = 1}) {
    if (_muted) return;
    final sfx = AudioPlayer(
      playerId: 'pvz_sfx_${DateTime.now().microsecondsSinceEpoch}',
    );
    _activeSfxPlayers.add(sfx);
    unawaited(_playSfxAsset(sfx, path, volume.clamp(0.0, 1.0) * _sfxVolume));
  }

  Future<void> _playBgmAsset(String path, {String? fallbackPath}) async {
    try {
      await _bgm.stop();
      await _bgm.setReleaseMode(ReleaseMode.loop);
      await _bgm.play(
        AssetSource(_assetPath(path)),
        volume: _effectiveBgmVolume,
      );
    } catch (_) {
      if (fallbackPath != null && fallbackPath != path) {
        await _playBgmAsset(fallbackPath);
      }
    }
  }

  String _assetPath(String path) {
    return path.startsWith('assets/') ? path.substring('assets/'.length) : path;
  }

  double get _effectiveBgmVolume => _currentBaseBgmVolume * _bgmVolume;

  Future<void> _playSfxAsset(
    AudioPlayer player,
    String path,
    double volume,
  ) async {
    StreamSubscription<void>? completeSub;
    var disposed = false;

    Future<void> disposePlayer() async {
      if (disposed) return;
      disposed = true;
      await completeSub?.cancel();
      _activeSfxPlayers.remove(player);
      await player.dispose();
    }

    try {
      await player.setReleaseMode(ReleaseMode.stop);
      completeSub = player.onPlayerComplete.listen((_) {
        unawaited(disposePlayer());
      });
      await player.play(AssetSource(_assetPath(path)), volume: volume);
      unawaited(
        Future<void>.delayed(const Duration(seconds: 6), disposePlayer),
      );
    } catch (_) {
      // A missing/unsupported SFX must never freeze gameplay.
      await disposePlayer();
    }
  }
}
