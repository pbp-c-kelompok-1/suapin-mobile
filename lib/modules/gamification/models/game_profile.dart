import 'package:suapin_mobile/modules/gamification/models/level_info.dart';
import 'package:suapin_mobile/modules/gamification/models/streak_info.dart';
import 'package:suapin_mobile/modules/gamification/services/parser.dart';

class GameProfile {
  final bool isStaff;
  final int id;
  final int userID;
  final String username;

  final LevelInfo level;
  final StreakInfo streak;

  final DateTime? lastActivityDate;
  final bool scannedToday;

  GameProfile({
    required this.isStaff,
    required this.id,
    required this.userID,
    required this.username,
    required this.level,
    required this.streak,
    this.lastActivityDate,
    required this.scannedToday,
  });

  factory GameProfile.fromJson(Map<String, dynamic> json) {
    return GameProfile(
      isStaff: Parser.toBool(json['is_staff']) ?? false,
      id: Parser.toInt(json['id']) ?? 0,
      userID: Parser.toInt(json['user_id']) ?? 0,
      username: Parser.toStr(json['username']) ?? 'Pejuang Hijau',
      level: LevelInfo.fromJson(json['level'] as Map<String, dynamic>),
      streak: StreakInfo.fromJson(json['streak'] as Map<String, dynamic>),
      lastActivityDate: Parser.toDate(json['last_activity_date']),
      scannedToday: Parser.toBool(json['scanned_today']) ?? false,
    );
  }
}
