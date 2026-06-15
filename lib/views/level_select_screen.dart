import 'package:flutter/material.dart';

import '../models/level_config.dart';
import '../services/game_audio.dart';
import 'battle_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B100D),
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
              decoration: BoxDecoration(color: Colors.black.withAlpha(170)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(44, 24, 44, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
                          GameAudio.playMenuMusic();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF303221),
                          side: const BorderSide(
                            color: Color(0xFF603F33),
                            width: 3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'CHỌN MÀN CHƠI',
                        style: TextStyle(
                          color: Color(0xFFFFD84D),
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(color: Colors.black, offset: Offset(3, 3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.builder(
                      itemCount: levelConfigs.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 360,
                            mainAxisExtent: 252,
                            crossAxisSpacing: 18,
                            mainAxisSpacing: 18,
                          ),
                      itemBuilder: (context, index) {
                        final level = levelConfigs[index];
                        return _LevelCard(
                          level: level,
                          onPlay: () => _showLevelIntro(context, level),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLevelIntro(BuildContext context, LevelConfig level) {
    if (!level.unlocked) return;
    GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1B100D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFFFB347), width: 3),
        ),
        child: SizedBox(
          width: 660,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${level.icon} Màn ${level.number}: ${level.name}',
                  style: const TextStyle(
                    color: Color(0xFFFFD84D),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  level.subtitle,
                  style: const TextStyle(
                    color: Color(0xFFFFDBCF),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                _IntroBlock(title: 'Bối cảnh', text: level.description),
                _IntroBlock(title: 'Cơ chế môi trường', text: level.mechanic),
                _IntroBlock(
                  title: 'Chiến thuật khắc chế',
                  text: level.strategy,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'ĐỂ SAU',
                        style: TextStyle(color: Color(0xFFFFDBCF)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        GameAudio.playSfx(GameSfx.uiClick, volume: 0.45);
                        GameAudio.playLevelMusic(level);
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BattleScreen(level: level),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('BẮT ĐẦU'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD1380D),
                        foregroundColor: const Color(0xFFF9E534),
                        textStyle: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final LevelConfig level;
  final VoidCallback onPlay;

  const _LevelCard({required this.level, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final locked = !level.unlocked;
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF2B1813),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: locked ? const Color(0xFF6D493F) : const Color(0xFFFFB347),
            width: 3,
          ),
          boxShadow: locked
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFFFFB347).withAlpha(45),
                    blurRadius: 16,
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(level.icon, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Màn ${level.number}',
                      style: const TextStyle(
                        color: Color(0xFFFFD84D),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Icon(
                    locked ? Icons.lock : Icons.check_circle,
                    color: locked ? Colors.white54 : Colors.lightGreenAccent,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                level.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                level.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFFDBCF),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  locked
                      ? 'Đang khóa. Hoàn thiện màn trước để mở.'
                      : level.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE4E4CC),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: locked ? null : onPlay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1380D),
                    disabledBackgroundColor: const Color(0xFF3A2018),
                    foregroundColor: const Color(0xFFF9E534),
                    disabledForegroundColor: Colors.white38,
                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  child: Text(locked ? 'ĐANG KHÓA' : 'XEM CƠ CHẾ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroBlock extends StatelessWidget {
  final String title;
  final String text;

  const _IntroBlock({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD84D),
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFFFFDBCF),
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
