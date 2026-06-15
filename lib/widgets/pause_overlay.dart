import 'package:flutter/material.dart';

class PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onReset;
  final VoidCallback onExit;

  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onReset,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 430;
          final panelWidth = (constraints.maxWidth - 24).clamp(260.0, 360.0);
          final panelMaxHeight = constraints.maxHeight - 24;
          final panelPadding = compact ? 14.0 : 24.0;
          final iconSize = compact ? 42.0 : 68.0;
          final titleSize = compact ? 20.0 : 26.0;
          final buttonHeight = compact ? 42.0 : 54.0;
          final buttonGap = compact ? 8.0 : 12.0;

          return Container(
            color: Colors.black.withAlpha(160),
            child: Center(
              child: SizedBox(
                width: panelWidth,
                height: panelMaxHeight,
                child: Container(
                  padding: EdgeInsets.all(panelPadding),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFFB74D),
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.pause_circle_filled,
                          size: iconSize,
                          color: Colors.yellowAccent,
                        ),
                        SizedBox(height: compact ? 6 : 10),
                        Text(
                          'GAME PAUSED',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: titleSize,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            shadows: const [
                              Shadow(color: Colors.black, offset: Offset(3, 3)),
                            ],
                          ),
                        ),
                        SizedBox(height: compact ? 14 : 24),
                        _PauseMenuButton(
                          icon: Icons.play_arrow,
                          label: 'TIẾP TỤC',
                          color: Colors.green,
                          height: buttonHeight,
                          compact: compact,
                          onPressed: onResume,
                        ),
                        SizedBox(height: buttonGap),
                        _PauseMenuButton(
                          icon: Icons.restart_alt,
                          label: 'RESET',
                          color: Colors.orange,
                          height: buttonHeight,
                          compact: compact,
                          onPressed: onReset,
                        ),
                        SizedBox(height: buttonGap),
                        _PauseMenuButton(
                          icon: Icons.logout,
                          label: 'OUT GAME',
                          color: Colors.redAccent,
                          height: buttonHeight,
                          compact: compact,
                          onPressed: onExit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PauseMenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double height;
  final bool compact;
  final VoidCallback onPressed;

  const _PauseMenuButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.height,
    required this.compact,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
            side: BorderSide(color: Colors.white.withAlpha(100), width: 2),
          ),
          textStyle: TextStyle(
            fontSize: compact ? 14 : 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: compact ? 18 : 24),
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ),
    );
  }
}
