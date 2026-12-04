import 'package:suapin_mobile/modules/gamification/models/level_info.dart';
import 'package:suapin_mobile/modules/gamification/models/streak_info.dart';

class GameProfile {
  final int id;
  final int userID;
  final String username;

  final LevelInfo level;
  final StreakInfo streak;

  final DateTime? lastActivityDate;
  final bool scannedToday;

  GameProfile({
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
      id: json['id'],
      userID: json['user_id'],
      username: json['username'],
      level: LevelInfo.fromJson(json['level']),
      streak: StreakInfo.fromJson(json['streak']),
      scannedToday: json['scanned_today'],
    );
  }
}

/*
{
    "id": 5,
    "user_id": 5,
    "username": "john_suap",
    "level": 1,
    "tier": "Pemula Sadar",
    "next_tier": {
        "level": 10,
        "name": "Pejuang Hijau"
    },
    "is_max_level": false,
    "total_xp": 33,
    "xp_progress": {
        "current": 33,
        "needed": 60,
        "percent": 55
    },
    "xp_to_next": 27,
    "current_streak": 3,
    "effective_streak": 0,
    "record_streak": 3,
    "last_activity_date": "2026-10-28",
    "scanned_today": false,
    "next_streak_goal": 7,
    "streak_freezes": 0,
    "freeze_week_start": null,
    "freezes_claimed_this_week": 0,
    "freeze_claims_remaining": 2,
    "can_claim_freeze": true
}
*/
