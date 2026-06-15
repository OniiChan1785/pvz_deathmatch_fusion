import 'package:flutter/material.dart';
import '../services/game_audio.dart';
import '../widgets/audio_settings_dialog.dart';
import '../widgets/codex_dialog.dart';
import 'battle_screen.dart';
import 'level_select_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    GameAudio.playMenuMusic();
  }

  void _toggleAudio() {
    setState(() {
      GameAudio.toggleMuted();
    });
    if (!GameAudio.isMuted) {
      GameAudio.playMenuMusic();
      GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    }
  }

  void _openBattle(BuildContext context) {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    GameAudio.playBattleMusic();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BattleScreen()),
    );
  }

  void _openLevelSelect(BuildContext context) {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    GameAudio.playLevelSelectMusic();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
    );
  }

  void _openAudioSettings() {
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
    showDialog(
      context: context,
      builder: (context) => const AudioSettingsDialog(),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/menu_background_clean.png',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.95,
                  colors: [
                    Colors.black.withAlpha(75),
                    Colors.black.withAlpha(195),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 24, right: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CodexMenuButton(
                      onPressed: () {
                        GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
                        showDialog(
                          context: context,
                          builder: (context) => const CodexDialog(),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _IconMenuButton(
                      icon: GameAudio.isMuted
                          ? Icons.volume_off
                          : Icons.volume_up,
                      onPressed: _toggleAudio,
                    ),
                    const SizedBox(width: 12),
                    _IconMenuButton(
                      icon: Icons.settings,
                      onPressed: _openAudioSettings,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 560;
                final logoWidth = compact ? 250.0 : 400.0;
                final logoHeight = compact ? 150.0 : 270.0;
                final gap = compact ? 12.0 : 34.0;
                final buttonWidth = compact ? 320.0 : 360.0;
                final buttonHeight = compact ? 54.0 : 74.0;
                final buttonFontSize = compact ? 22.0 : 28.0;
                final buttonGap = compact ? 12.0 : 24.0;

                return Center(
                  child: Transform.translate(
                    offset: Offset(0, compact ? 8 : -8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MainLogo(width: logoWidth, height: logoHeight),
                        SizedBox(height: gap),
                        SizedBox(
                          width: buttonWidth,
                          child: Column(
                            children: [
                              _WoodButton(
                                label: 'CHƠI NGAY',
                                isPrimary: true,
                                height: buttonHeight,
                                fontSize: buttonFontSize,
                                onPressed: () => _openBattle(context),
                              ),
                              SizedBox(height: buttonGap),
                              _WoodButton(
                                label: 'CHỌN MÀN CHƠI',
                                isPrimary: false,
                                height: buttonHeight,
                                fontSize: buttonFontSize,
                                onPressed: () => _openLevelSelect(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.only(left: 48, bottom: 24),
                child: _SignatureBadge(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainLogo extends StatelessWidget {
  final double width;
  final double height;

  const _MainLogo({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: RadialGradient(
            colors: [
              const Color(0xFF78DC77).withAlpha(72),
              Colors.black.withAlpha(0),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF78DC77).withAlpha(70),
              blurRadius: 54,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Image.asset(
          'assets/images/stitch_logo.png',
          width: width,
          height: height,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

class _WoodButton extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final double height;
  final double fontSize;
  final VoidCallback onPressed;

  const _WoodButton({
    required this.label,
    required this.isPrimary,
    required this.height,
    required this.fontSize,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final background = isPrimary
        ? const Color(0xFFD1380D)
        : const Color(0xFF4A2A24);
    final border = isPrimary
        ? const Color(0xFFE86A25)
        : const Color(0xFF6D493F);
    final shadow = isPrimary
        ? const Color(0xFF5A2E22)
        : const Color(0xFF1B0A05);
    final textColor = isPrimary
        ? const Color(0xFFF9E534)
        : const Color(0xFFFFDBCF);

    return Transform.translate(
      offset: const Offset(0, -4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: shadow,
          borderRadius: BorderRadius.circular(36),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: Size.fromHeight(height),
              backgroundColor: background,
              foregroundColor: textColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(36),
                side: BorderSide(color: border, width: 4),
              ),
            ),
            onPressed: onPressed,
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                shadows: const [
                  Shadow(color: Colors.black, offset: Offset(3, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CodexMenuButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CodexMenuButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.menu_book, size: 22),
      label: const Text('SỔ TAY'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF303221),
        foregroundColor: const Color(0xFFFFD84D),
        fixedSize: const Size(128, 56),
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF603F33), width: 4),
        ),
      ),
    );
  }
}

class _IconMenuButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _IconMenuButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: const Color(0xFFFFDBCF)),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF303221),
        side: const BorderSide(color: Color(0xFF603F33), width: 4),
        fixedSize: const Size(56, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _SignatureBadge extends StatelessWidget {
  const _SignatureBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(130),
        border: Border.all(color: const Color(0xFF6F7A6B)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/stitch_logo.png',
              width: 82,
              height: 56,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(width: 10),
            const Text(
              '© 2026',
              style: TextStyle(
                color: Color(0xFFE4E4CC),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
