import 'package:flutter/material.dart';

import '../models/plant.dart';

class BattleTopBar extends StatelessWidget implements PreferredSizeWidget {
  final int sun;
  final CursorMode currentMode;
  final bool isPaused;
  final int handCooldownTicks;
  final bool showCooldownToggle;
  final bool cooldownsEnabled;
  final double waveProgress;
  final String waveLabel;
  final String nextWaveText;
  final ValueChanged<CursorMode> onToolSelected;
  final VoidCallback onRecipePressed;
  final VoidCallback onSettingsPressed;
  final VoidCallback onPausePressed;
  final VoidCallback onToggleCooldowns;

  const BattleTopBar({
    super.key,
    required this.sun,
    required this.currentMode,
    required this.isPaused,
    required this.handCooldownTicks,
    required this.showCooldownToggle,
    required this.cooldownsEnabled,
    required this.waveProgress,
    required this.waveLabel,
    required this.nextWaveText,
    required this.onToolSelected,
    required this.onRecipePressed,
    required this.onSettingsPressed,
    required this.onPausePressed,
    required this.onToggleCooldowns,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 42);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        'Sun: $sun ☀️',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
      ),
      backgroundColor: Colors.orangeAccent,
      foregroundColor: Colors.white,
      elevation: 4,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(42),
        child: _WaveProgressBar(
          progress: waveProgress,
          label: waveLabel,
          nextWaveText: nextWaveText,
        ),
      ),
      actions: [
        Tooltip(
          message: 'Sổ công thức Fusion',
          child: IconButton(
            onPressed: onRecipePressed,
            icon: const Icon(Icons.menu_book, size: 26),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF5B4433),
              foregroundColor: const Color(0xFFFFD84D),
              side: BorderSide(color: Colors.white.withAlpha(85), width: 2),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _TopToolButton(
          mode: CursorMode.hand,
          icon: '🖐️',
          currentMode: currentMode,
          onSelected: onToolSelected,
        ),
        if (handCooldownTicks > 0)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(95),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  'Tay ${(handCooldownTicks / 20).ceil()}s',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        _TopToolButton(
          mode: CursorMode.shovel,
          icon: '⛏️',
          currentMode: currentMode,
          onSelected: onToolSelected,
        ),
        if (showCooldownToggle) ...[
          const SizedBox(width: 8),
          _CooldownToggleButton(
            enabled: cooldownsEnabled,
            onPressed: onToggleCooldowns,
          ),
        ],
        const SizedBox(width: 12),
        Tooltip(
          message: 'Cài đặt âm thanh',
          child: IconButton(
            onPressed: onSettingsPressed,
            icon: const Icon(Icons.settings, size: 24),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF5B4433),
              foregroundColor: const Color(0xFFFFDBCF),
              side: BorderSide(color: Colors.white.withAlpha(85), width: 2),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _PauseButton(isPaused: isPaused, onPressed: onPausePressed),
        const SizedBox(width: 12),
      ],
    );
  }
}

class _WaveProgressBar extends StatelessWidget {
  final double progress;
  final String label;
  final String nextWaveText;

  const _WaveProgressBar({
    required this.progress,
    required this.label,
    required this.nextWaveText,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    return Container(
      height: 42,
      padding: const EdgeInsets.fromLTRB(88, 4, 150, 7),
      color: Colors.orangeAccent,
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 112,
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Colors.black54, offset: Offset(1, 1)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(70),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        Container(
                          width: constraints.maxWidth * clampedProgress,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.lightGreenAccent,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [
                              BoxShadow(color: Colors.green, blurRadius: 4),
                            ],
                          ),
                        ),
                        for (final marker in const [1 / 3, 2 / 3, 1.0])
                          Positioned(
                            left: constraints.maxWidth * marker - 8,
                            child: const Text(
                              '🚩',
                              style: TextStyle(
                                fontSize: 16,
                                shadows: [
                                  Shadow(
                                    color: Colors.black,
                                    offset: Offset(1, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Sắp tới: $nextWaveText',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFFF6C7),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(color: Colors.black54, offset: Offset(1, 1))],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopToolButton extends StatelessWidget {
  final CursorMode mode;
  final String icon;
  final CursorMode currentMode;
  final ValueChanged<CursorMode> onSelected;

  const _TopToolButton({
    required this.mode,
    required this.icon,
    required this.currentMode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentMode == mode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: Text(icon, style: const TextStyle(fontSize: 24)),
        style: IconButton.styleFrom(
          backgroundColor: isSelected
              ? Colors.yellowAccent[100]
              : Colors.white24,
          side: BorderSide(
            color: isSelected ? Colors.orange : Colors.transparent,
            width: 2,
          ),
        ),
        onPressed: () => onSelected(mode),
        tooltip: mode == CursorMode.hand
            ? 'Bàn tay (Dời cây)'
            : 'Xẻng (Nhổ cây)',
      ),
    );
  }
}

class _CooldownToggleButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const _CooldownToggleButton({required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: enabled ? 'Tắt hồi chiêu cây' : 'Bật hồi chiêu cây',
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(enabled ? Icons.timer : Icons.timer_off, size: 18),
        label: Text(enabled ? 'CD ON' : 'CD OFF'),
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? const Color(0xFF5B4433) : Colors.green,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: Colors.white.withAlpha(85), width: 2),
          ),
        ),
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  final bool isPaused;
  final VoidCallback onPressed;

  const _PauseButton({required this.isPaused, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: isPaused ? Colors.green : Colors.redAccent,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: Colors.black45,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: Colors.white.withAlpha(90), width: 2),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
        ),
        onPressed: onPressed,
        icon: Icon(isPaused ? Icons.play_arrow : Icons.pause, size: 20),
        label: Text(isPaused ? 'TIẾP TỤC' : 'TẠM DỪNG'),
      ),
    );
  }
}
