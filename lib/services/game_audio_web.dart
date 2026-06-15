// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;

class GameAudioPlatform {
  html.AudioElement? _bgm;
  bool _muted = false;
  String? _currentBgmPath;
  String? _fallbackBgmPath;
  double _currentBaseBgmVolume = 1;
  double _bgmVolume = 1;
  double _sfxVolume = 1;
  bool _unlockRetryInstalled = false;

  bool get isMuted => _muted;
  double get bgmVolume => _bgmVolume;
  double get sfxVolume => _sfxVolume;

  Future<void> playBgm(
    String path, {
    String? fallbackPath,
    double volume = 1,
  }) async {
    if (_currentBgmPath == path && _bgm != null) {
      _currentBaseBgmVolume = volume.clamp(0.0, 1.0);
      _bgm!
        ..muted = _muted
        ..volume = _effectiveBgmVolume(_currentBaseBgmVolume);
      await _safePlay(_bgm!);
      _installUnlockRetry();
      return;
    }

    stopBgm();
    _currentBgmPath = path;
    _fallbackBgmPath = fallbackPath;
    _currentBaseBgmVolume = volume.clamp(0.0, 1.0);
    _bgm = html.AudioElement(_webAssetPath(path))
      ..loop = true
      ..preload = 'auto'
      ..muted = _muted
      ..volume = _effectiveBgmVolume(_currentBaseBgmVolume)
      ..style.display = 'none';
    _bgm!.onError.first.then((_) async {
      if (_fallbackBgmPath != null && _fallbackBgmPath != _currentBgmPath) {
        await playBgm(_fallbackBgmPath!, volume: _currentBaseBgmVolume);
      }
    });
    html.document.body?.append(_bgm!);
    await _safePlay(_bgm!);
    _installUnlockRetry();
  }

  Future<void> _retryBgmAfterUserGesture() async {
    final bgm = _bgm;
    if (bgm == null || _muted) return;
    await _safePlay(bgm);
  }

  void _installUnlockRetry() {
    if (_unlockRetryInstalled) return;
    _unlockRetryInstalled = true;

    void retry(html.Event _) {
      unawaited(_retryBgmAfterUserGesture());
    }

    html.window.addEventListener('pointerdown', retry);
    html.window.addEventListener('keydown', retry);
    html.window.addEventListener('touchstart', retry);
  }

  void stopBgm() {
    _bgm?.pause();
    _bgm?.remove();
    _bgm = null;
    _currentBgmPath = null;
    _fallbackBgmPath = null;
  }

  void setMuted(bool muted) {
    _muted = muted;
    _bgm?.muted = muted;
  }

  void setBgmVolume(double volume) {
    _bgmVolume = volume.clamp(0.0, 1.0);
    _bgm?.volume = _effectiveBgmVolume(_currentBaseBgmVolume);
  }

  void setSfxVolume(double volume) {
    _sfxVolume = volume.clamp(0.0, 1.0);
  }

  void playSfx(String path, {double volume = 1}) {
    if (_muted) return;
    final sfx = html.AudioElement(_webAssetPath(path))
      ..preload = 'auto'
      ..volume = volume.clamp(0.0, 1.0) * _sfxVolume;
    unawaited(_safePlay(sfx));
  }

  double _effectiveBgmVolume(double baseVolume) {
    return (baseVolume.clamp(0.0, 1.0) * _bgmVolume).clamp(0.0, 1.0);
  }

  String _webAssetPath(String path) {
    if (path.startsWith('http') || path.startsWith('data:')) return path;
    if (path.startsWith('assets/')) return 'assets/$path';
    return path;
  }

  Future<bool> _safePlay(html.AudioElement audio) async {
    try {
      // Do not await the browser play promise here. Chrome rejects autoplay
      // before a user gesture, and debuggers may pause on that rejection even
      // when it is caught. The retry hook starts BGM after the first click/key.
      unawaited(audio.play().catchError((_) => false));
      return true;
    } catch (_) {
      // Missing assets or browser autoplay blocking should not break gameplay.
      return false;
    }
  }
}
