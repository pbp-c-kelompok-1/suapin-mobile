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
  /// Slug unik dari backend, dipakai untuk DELETE /badges/<code>/.
  final String code;
  final String name;
  final String description;
  final bool unlocked;
  final IconData icon;
  final BadgeMaterial material;

  /// 'scan_amount' atau 'streak_duration'.
  final String criteriaType;
  final int threshold;

  /// 0 = umum ... 2 = langka (sama dengan badge_rarity di backend).
  final int rarity;

  /// Hanya terisi untuk lencana yang sudah terbuka.
  final DateTime? earnedAt;

  const BadgeInfo({
    this.code = '',
    required this.name,
    required this.description,
    required this.unlocked,
    required this.icon,
    required this.material,
    this.criteriaType = '',
    this.threshold = 0,
    this.rarity = 0,
    this.earnedAt,
  });

  factory BadgeInfo.fromJson(Map<String, dynamic> json) => BadgeInfo(
        name: Parser.toStr(json['name']) ?? 'Lencana',
        description: Parser.toStr(json['description']) ?? '',
        unlocked: Parser.toBool(json['unlocked']) ?? false,
        icon: Parser.toIcon(json['icon']) ?? Icons.question_mark_rounded,
        material: Parser.toMaterial(json['material']) ?? BadgeMaterial.bronze,
      );

  /// [json] adalah satu item dari /gamification/api/user/badges/.
  /// Item `unlocked` dibungkus {"badge": {...}}, item `locked` langsung berisi field badge.
  factory BadgeInfo.fromApi(
    Map<String, dynamic> json, {
    required bool unlocked,
  }) {
    final badge = (unlocked ? json['badge'] : json) as Map<String, dynamic>;
    return BadgeInfo(
      code: Parser.toStr(badge['code']) ?? '',
      name: Parser.toStr(badge['name']) ?? 'Lencana',
      description: Parser.toStr(badge['description']) ?? '',
      unlocked: unlocked,
      icon: Parser.toIcon(badge['icon']) ?? Icons.question_mark_rounded,
      // Dulu membaca json['material'], padahal untuk lencana terbuka field ini ada di dalam `badge`.
      material: Parser.toMaterial(badge['material']) ?? BadgeMaterial.bronze,
      criteriaType: Parser.toStr(badge['criteria_type']) ?? '',
      threshold: Parser.toInt(badge['threshold']) ?? 0,
      rarity: Parser.toInt(badge['rarity']) ?? 0,
      earnedAt:
          unlocked ? Parser.toDate(badge['earned_at_raw'])?.toLocal() : null,
    );
  }
}