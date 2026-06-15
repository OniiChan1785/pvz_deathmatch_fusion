import 'dart:math' as math;

import 'package:flutter/material.dart';

class BoardIcon extends StatelessWidget {
  final String icon;

  const BoardIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSide = math.min(constraints.maxWidth, constraints.maxHeight);
        final side = maxSide.isFinite ? maxSide.clamp(24.0, 46.0) : 46.0;
        final fontSize = (side * 0.74).clamp(18.0, 34.0);

        return SizedBox(
          width: side,
          height: side,
          child: Center(
            child: Transform.translate(
              offset: Offset(0, -side * 0.02),
              child: Text(
                icon,
                textAlign: TextAlign.center,
                strutStyle: StrutStyle(
                  fontSize: fontSize,
                  height: 1,
                  forceStrutHeight: true,
                ),
                style: TextStyle(fontSize: fontSize, height: 1),
              ),
            ),
          ),
        );
      },
    );
  }
}
