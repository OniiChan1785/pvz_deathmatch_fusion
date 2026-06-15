import 'package:flutter/material.dart';

enum DamageTextType { normal, critical, poison, pierce, heal, blocked }

class DamageText {
  final int row;
  final double col;
  final int amount;
  final DamageTextType type;
  int life;
  double offsetY = 0;

  DamageText(
    this.row,
    this.col,
    this.amount,
    this.life, {
    this.type = DamageTextType.normal,
  });
}

enum FieldHazardType { miasma, cursedMud }

class FieldHazard {
  final int row;
  final double col;
  final FieldHazardType type;
  int life;

  FieldHazard(this.row, this.col, this.type, this.life);
}

class FloatingLabel {
  final int row;
  final double col;
  final String text;
  final Color color;
  int life;
  double offsetY = 0;

  FloatingLabel(this.row, this.col, this.text, this.color, this.life);
}

class EffectBurst {
  final int row;
  final double col;
  final Color color;
  int life;
  final int maxLife;

  EffectBurst(this.row, this.col, this.color, this.life) : maxLife = life;
}
