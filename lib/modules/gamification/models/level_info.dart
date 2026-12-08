import 'package:suapin_mobile/modules/gamification/services/parser.dart';

class LevelInfo {
  final int current;
  final String tier;
  final int totalXP;
  final bool isMax;
  final NextTier? nextTier;
  final XpProgress xpProgress;
  final int xpToNext;

  LevelInfo({
    required this.current,
    required this.tier,
    required this.totalXP,
    required this.isMax,
    required this.nextTier,
    required this.xpProgress,
    required this.xpToNext,
  });

  factory LevelInfo.fromJson(Map<String, dynamic> json) {
    return LevelInfo(
      current: Parser.toInt(json['current']) ?? 1,
      tier: Parser.toStr(json['tier']) ?? 'Pemula Sadar',
      totalXP: Parser.toInt(json['total_xp']) ?? 0,
      isMax: Parser.toBool(json['is_max']) ?? false,
      nextTier: NextTier.fromJson(Parser.toMap(json['next_tier']) ?? const {}),
      xpProgress: XpProgress.fromJson(Parser.toMap(json['xp_progress']) ?? const {}),
      xpToNext: Parser.toInt(json['xp_to_next']) ?? 0,
    );
  }
}

class NextTier {
  final int level;
  final String name;

  const NextTier({required this.level, required this.name});

  factory NextTier.fromJson(Map<String, dynamic> json) {
    return NextTier(
      level: Parser.toInt(json['level']) ?? 1,
      name: Parser.toStr(json['name']) ?? '',
    );
  }
}

class XpProgress {
  final int current;
  final int needed;
  final int percent;

  const XpProgress({
    required this.current,
    required this.needed,
    required this.percent,
  });

  factory XpProgress.fromJson(Map<String, dynamic> json) {
    return XpProgress(
      current: Parser.toInt(json['current']) ?? 0,
      needed: Parser.toInt(json['needed']) ?? 0,
      percent: Parser.toInt(json['percent']) ?? 0,
    );
  }
}
