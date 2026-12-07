import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/gamification/services/parser.dart';

enum BadgeMaterial {
  bronze(
    baseColor: Color(0xFFC78034),
    shineColor: Color(0xFFFA9932),
    shadowColor: Color(0xFF8F5211),
  ),
  silver(
    baseColor: Color(0xFFBEBEBE),
    shineColor: Color(0xFFF0F0F0),
    shadowColor: Color(0xFF7D7D7D),
  ),
  gold(
    baseColor: Color(0xFFD1C300),
    shineColor: Color(0xFFE7F800),
    shadowColor: Color(0xFFA97B11),
  );

  const BadgeMaterial({
    required this.baseColor,
    required this.shineColor,
    required this.shadowColor,
  });

  final Color baseColor;
  final Color shineColor;
  final Color shadowColor;
}

class BadgeInfo {
  final String name;
  final String description;
  final bool unlocked;
  final IconData icon;
  final BadgeMaterial material;

  const BadgeInfo({
    required this.name,
    required this.description,
    required this.unlocked,
    required this.icon,
    required this.material
  });

  factory BadgeInfo.fromJson(Map<String, dynamic> json) => BadgeInfo(
    name: Parser.toStr(json['name']) ?? 'Lencana',
    description: Parser.toStr(json['description']) ?? '',
    unlocked: Parser.toBool(json['unlocked']) ?? false,
    icon: Parser.toIcon(json['icon']) ?? Icons.question_mark_rounded,
    material: Parser.toMaterial(json['material']) ?? BadgeMaterial.bronze
  );

  factory BadgeInfo.fromApi(
    Map<String, dynamic> json, {
    required bool unlocked,
  }) {
    final badge = (unlocked ? json['badge'] : json) as Map<String, dynamic>;
    return BadgeInfo(
      name: Parser.toStr(badge['name']) ?? 'Lencana',
      description: Parser.toStr(badge['description']) ?? '',
      unlocked: unlocked,
      icon: Parser.toIcon(badge['icon']) ?? Icons.question_mark_rounded,
      material: Parser.toMaterial(json['material']) ?? BadgeMaterial.bronze
    );
  }
}
