import 'package:suapin_mobile/modules/gamification/services/parser.dart';

class DayInfo {
  final String state;
  final bool isToday;

  DayInfo({required this.state, required this.isToday});

  factory DayInfo.fromJson(Map<String, dynamic> json) {
    return DayInfo(
      state: Parser.toStr(json['state']) ?? 'missed',
      isToday: Parser.toBool(json['is_today']) ?? false,
    );
  }
}

class WeekInfo {
  final DayInfo mon;
  final DayInfo tue;
  final DayInfo wed;
  final DayInfo thu;
  final DayInfo fri;
  final DayInfo sat;
  final DayInfo sun;

  WeekInfo({
    required this.mon,
    required this.tue,
    required this.wed,
    required this.thu,
    required this.fri,
    required this.sat,
    required this.sun,
  });

  factory WeekInfo.fromJson(Map<String, dynamic> json) {
    return WeekInfo(
      mon: DayInfo.fromJson(Parser.toMap(json['mon']) ?? const {}),
      tue: DayInfo.fromJson(Parser.toMap(json['tue']) ?? const {}),
      wed: DayInfo.fromJson(Parser.toMap(json['wed']) ?? const {}),
      thu: DayInfo.fromJson(Parser.toMap(json['thu']) ?? const {}),
      fri: DayInfo.fromJson(Parser.toMap(json['fri']) ?? const {}),
      sat: DayInfo.fromJson(Parser.toMap(json['sat']) ?? const {}),
      sun: DayInfo.fromJson(Parser.toMap(json['sun']) ?? const {}),
    );
  }
}

class StreakInfo {
  final int current;
  final int effective;
  final int record;
  final int nextGoal;
  final int freezes;
  final DateTime? freezeWeekStart;
  final int freezesClaimed;
  final int freezeClaimsRemaining;
  final bool canClaimFreeze;

  StreakInfo({
    required this.current,
    required this.effective,
    required this.record,
    required this.nextGoal,
    required this.freezes,
    this.freezeWeekStart,
    required this.freezesClaimed,
    required this.freezeClaimsRemaining,
    required this.canClaimFreeze,
  });

  factory StreakInfo.fromJson(Map<String, dynamic> json) {
    //int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    return StreakInfo(
      current: Parser.toInt(json['current']) ?? 0,
      effective: Parser.toInt(json['effective']) ?? 0,
      record: Parser.toInt(json['record']) ?? 0,
      nextGoal: Parser.toInt(json['next_goal']) ?? 0,
      freezes: Parser.toInt(json['freezes']) ?? 0,
      freezeWeekStart: Parser.toDate(json['freeze_week_start']),
      freezesClaimed: Parser.toInt('freezes_claimed') ?? 0,
      freezeClaimsRemaining:
          Parser.toInt(json['freezes_claims_remaining']) ?? 0,
      canClaimFreeze: Parser.toBool(json['can_claim_freeze']) ?? false,
    );
  }
}
