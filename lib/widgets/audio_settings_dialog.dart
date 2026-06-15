import 'package:flutter/material.dart';

import '../services/game_audio.dart';

class AudioSettingsDialog extends StatefulWidget {
  const AudioSettingsDialog({super.key});

  @override
  State<AudioSettingsDialog> createState() => _AudioSettingsDialogState();
}

class _AudioSettingsDialogState extends State<AudioSettingsDialog> {
  late double _bgmVolume;
  late double _sfxVolume;

  @override
  void initState() {
    super.initState();
    _bgmVolume = GameAudio.bgmVolume;
    _sfxVolume = GameAudio.sfxVolume;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1B100D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFFFB347), width: 3),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.volume_up, color: Color(0xFFFFD84D)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'ÂM THANH',
                      style: TextStyle(
                        color: Color(0xFFFFD84D),
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Color(0xFFFFDBCF)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _VolumeSlider(
                icon: Icons.music_note,
                label: 'Nhạc nền',
                value: _bgmVolume,
                onChanged: (value) {
                  setState(() => _bgmVolume = value);
                  GameAudio.setBgmVolume(value);
                },
              ),
              const SizedBox(height: 10),
              _VolumeSlider(
                icon: Icons.bolt,
                label: 'Hiệu ứng',
                value: _sfxVolume,
                onChanged: (value) {
                  setState(() => _sfxVolume = value);
                  GameAudio.setSfxVolume(value);
                  GameAudio.playSfx(GameSfx.uiClick, volume: 0.55);
                },
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => GameAudio.toggleMuted());
                },
                icon: Icon(
                  GameAudio.isMuted ? Icons.volume_off : Icons.volume_up,
                ),
                label: Text(GameAudio.isMuted ? 'ĐANG TẮT ÂM' : 'ĐANG BẬT ÂM'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GameAudio.isMuted
                      ? const Color(0xFF5B4433)
                      : const Color(0xFFD1380D),
                  foregroundColor: const Color(0xFFFFF6C7),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _VolumeSlider({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFFDBCF)),
        const SizedBox(width: 10),
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFFFDBCF),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 1,
            divisions: 10,
            activeColor: const Color(0xFFFFD84D),
            inactiveColor: Colors.white24,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            '${(value * 100).round()}%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Color(0xFFFFF6C7),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}
