
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/models/level_info.dart';
import 'package:suapin_mobile/modules/gamification/models/streak_info.dart';

void main() {
  group('BadgeMaterial', () {
    test('should have correct bronze colors', () {
      expect(BadgeMaterial.bronze.baseColor, const Color(0xFFC78034));
      expect(BadgeMaterial.bronze.shineColor, const Color(0xFFFA9932));
      expect(BadgeMaterial.bronze.shadowColor, const Color(0xFF8F5211));
    });

    test('should have correct silver colors', () {
      expect(BadgeMaterial.silver.baseColor, const Color(0xFFBEBEBE));
      expect(BadgeMaterial.silver.shineColor, const Color(0xFFF0F0F0));
      expect(BadgeMaterial.silver.shadowColor, const Color(0xFF7D7D7D));
    });

    test('should have correct gold colors', () {
      expect(BadgeMaterial.gold.baseColor, const Color(0xFFD1C300));
      expect(BadgeMaterial.gold.shineColor, const Color(0xFFE7F800));
      expect(BadgeMaterial.gold.shadowColor, const Color(0xFFA97B11));
    });
  });

  group('BadgeInfo.fromJson', () {
    test('should parse valid JSON correctly', () {
      final badge = BadgeInfo.fromJson({
        'name': 'Eco Warrior',
        'description': 'Scan 10 items',
        'unlocked': true,
        'icon': 'eco',
        'material': 'gold',
      });

      expect(badge.name, 'Eco Warrior');
      expect(badge.description, 'Scan 10 items');
      expect(badge.unlocked, true);
      expect(badge.material, BadgeMaterial.gold);
      expect(badge.icon, isNotNull);
    });

    test('should use default values when fields are missing', () {
      final badge = BadgeInfo.fromJson({});

      expect(badge.name, 'Lencana');
      expect(badge.description, '');
      expect(badge.unlocked, false);
      expect(badge.material, BadgeMaterial.bronze);
      expect(badge.icon, Icons.question_mark_rounded);
    });

    test('should use default values for invalid fields', () {
      final badge = BadgeInfo.fromJson({
        'name': null,
        'description': null,
        'unlocked': null,
        'icon': null,
        'material': null,
      });

      expect(badge.name, 'Lencana');
      expect(badge.description, '');
      expect(badge.unlocked, false);
      expect(badge.material, BadgeMaterial.bronze);
      expect(badge.icon, Icons.question_mark_rounded);
    });
  });

  group('BadgeInfo.fromApi', () {
    final earnedAt = '2026-01-15T10:30:00Z';

    test('should parse unlocked badge from nested badge object', () {
      final badge = BadgeInfo.fromApi({
        'badge': {
          'code': 'eco-warrior',
          'name': 'Eco Warrior',
          'description': 'Scan 10 items',
          'icon': 'eco',
          'material': 'gold',
          'criteria_type': 'scan_amount',
          'threshold': 10,
          'rarity': 2,
          'earned_at_raw': earnedAt,
        },
      }, unlocked: true);

      expect(badge.code, 'eco-warrior');
      expect(badge.name, 'Eco Warrior');
      expect(badge.description, 'Scan 10 items');
      expect(badge.unlocked, true);
      expect(badge.material, BadgeMaterial.gold);
      expect(badge.criteriaType, 'scan_amount');
      expect(badge.threshold, 10);
      expect(badge.rarity, 2);
      expect(badge.earnedAt, isNotNull);
      expect(badge.earnedAt!.toUtc(), DateTime.parse(earnedAt));
    });

    test('should parse locked badge from root object', () {
      final badge = BadgeInfo.fromApi({
        'code': 'first-scan',
        'name': 'First Scan',
        'description': 'Complete your first scan',
        'icon': 'eco',
        'material': 'bronze',
        'criteria_type': 'scan_amount',
        'threshold': 1,
        'rarity': 0,
        'earned_at_raw': earnedAt,
      }, unlocked: false);

      expect(badge.code, 'first-scan');
      expect(badge.name, 'First Scan');
      expect(badge.unlocked, false);
      expect(badge.material, BadgeMaterial.bronze);
      expect(badge.criteriaType, 'scan_amount');
      expect(badge.threshold, 1);
      expect(badge.rarity, 0);
      expect(badge.earnedAt, isNull);
    });

    test('should use defaults when API fields are missing', () {
      final badge = BadgeInfo.fromApi({}, unlocked: false);

      expect(badge.code, '');
      expect(badge.name, 'Lencana');
      expect(badge.description, '');
      expect(badge.unlocked, false);
      expect(badge.material, BadgeMaterial.bronze);
      expect(badge.criteriaType, '');
      expect(badge.threshold, 0);
      expect(badge.rarity, 0);
      expect(badge.earnedAt, isNull);
    });

    test('should use defaults when unlocked badge fields are missing', () {
      final badge = BadgeInfo.fromApi({
        'badge': <String, dynamic>{},
      }, unlocked: true);

      expect(badge.code, '');
      expect(badge.name, 'Lencana');
      expect(badge.material, BadgeMaterial.bronze);
      expect(badge.criteriaType, '');
      expect(badge.threshold, 0);
      expect(badge.rarity, 0);
      expect(badge.earnedAt, isNull);
    });
  });

  group('GameProfile.fromJson', () {
    final json = {
      'is_staff': true,
      'id': 10,
      'user_id': 20,
      'username': 'eco_user',
      'level': {
        'current': 5,
        'tier': 'Eco Hero',
        'total_xp': 1200,
        'is_max': false,
        'next_tier': {
          'level': 6,
          'name': 'Eco Master',
        },
        'xp_progress': {
          'current': 200,
          'needed': 500,
          'percent': 40,
        },
        'xp_to_next': 300,
      },
      'streak': {
        'current': 7,
        'effective': 7,
        'record': 14,
        'next_goal': 10,
        'freezes': 2,
        'freeze_week_start': '2026-01-12',
        'freezes_claimed': 1,
        'freezes_claims_remaining': 2,
        'can_claim_freeze': true,
        'week': {},
      },
      'last_activity_date': '2026-01-15T10:00:00Z',
      'scanned_today': true,
    };

    test('should parse profile correctly', () {
      final profile = GameProfile.fromJson(json);

      expect(profile.isStaff, true);
      expect(profile.id, 10);
      expect(profile.userID, 20);
      expect(profile.username, 'eco_user');

      expect(profile.level.current, 5);
      expect(profile.level.tier, 'Eco Hero');
      expect(profile.level.totalXP, 1200);

      expect(profile.streak.current, 7);
      expect(profile.streak.effective, 7);
      expect(profile.streak.record, 14);

      expect(profile.lastActivityDate, isNotNull);
      expect(profile.scannedToday, true);
    });

    test('should use defaults for missing primitive fields', () {
      final profile = GameProfile.fromJson({
        'level': <String, dynamic>{},
        'streak': <String, dynamic>{},
      });

      expect(profile.isStaff, false);
      expect(profile.id, 0);
      expect(profile.userID, 0);
      expect(profile.username, 'Pejuang Hijau');
      expect(profile.lastActivityDate, isNull);
      expect(profile.scannedToday, false);
    });

    test('should parse nullable last activity date', () {
      final profile = GameProfile.fromJson({
        'level': <String, dynamic>{},
        'streak': <String, dynamic>{},
        'last_activity_date': null,
      });

      expect(profile.lastActivityDate, isNull);
    });

    test('should parse nested level and streak objects', () {
      final profile = GameProfile.fromJson({
        'level': {
          'current': 3,
          'total_xp': 500,
        },
        'streak': {
          'current': 5,
          'record': 10,
        },
      });

      expect(profile.level.current, 3);
      expect(profile.level.totalXP, 500);
      expect(profile.streak.current, 5);
      expect(profile.streak.record, 10);
    });
  });

  group('LevelInfo.fromJson', () {
    test('should parse valid JSON correctly', () {
      final level = LevelInfo.fromJson({
        'current': 5,
        'tier': 'Eco Hero',
        'total_xp': 1500,
        'is_max': false,
        'next_tier': {
          'level': 6,
          'name': 'Eco Master',
        },
        'xp_progress': {
          'current': 250,
          'needed': 500,
          'percent': 50,
        },
        'xp_to_next': 250,
      });

      expect(level.current, 5);
      expect(level.tier, 'Eco Hero');
      expect(level.totalXP, 1500);
      expect(level.isMax, false);
      expect(level.xpToNext, 250);

      expect(level.nextTier!.level, 6);
      expect(level.nextTier!.name, 'Eco Master');

      expect(level.xpProgress.current, 250);
      expect(level.xpProgress.needed, 500);
      expect(level.xpProgress.percent, 50);
    });

    test('should use defaults when fields are missing', () {
      final level = LevelInfo.fromJson({});

      expect(level.current, 1);
      expect(level.tier, 'Pemula Sadar');
      expect(level.totalXP, 0);
      expect(level.isMax, false);
      expect(level.xpToNext, 0);

      expect(level.nextTier!.level, 1);
      expect(level.nextTier!.name, '');

      expect(level.xpProgress.current, 0);
      expect(level.xpProgress.needed, 0);
      expect(level.xpProgress.percent, 0);
    });

    test('should handle null nested objects', () {
      final level = LevelInfo.fromJson({
        'next_tier': null,
        'xp_progress': null,
      });

      expect(level.nextTier!.level, 1);
      expect(level.nextTier!.name, '');
      expect(level.xpProgress.current, 0);
      expect(level.xpProgress.needed, 0);
      expect(level.xpProgress.percent, 0);
    });

    test('should parse max level correctly', () {
      final level = LevelInfo.fromJson({
        'current': 10,
        'tier': 'Legend',
        'is_max': true,
        'next_tier': null,
      });

      expect(level.current, 10);
      expect(level.isMax, true);
      expect(level.nextTier!.level, 1);
    });
  });

  group('NextTier.fromJson', () {
    test('should parse valid JSON', () {
      final tier = NextTier.fromJson({
        'level': 8,
        'name': 'Legend',
      });

      expect(tier.level, 8);
      expect(tier.name, 'Legend');
    });

    test('should use defaults when fields are missing', () {
      final tier = NextTier.fromJson({});

      expect(tier.level, 1);
      expect(tier.name, '');
    });
  });

  group('XpProgress.fromJson', () {
    test('should parse valid JSON', () {
      final progress = XpProgress.fromJson({
        'current': 300,
        'needed': 1000,
        'percent': 30,
      });

      expect(progress.current, 300);
      expect(progress.needed, 1000);
      expect(progress.percent, 30);
    });

    test('should use defaults when fields are missing', () {
      final progress = XpProgress.fromJson({});

      expect(progress.current, 0);
      expect(progress.needed, 0);
      expect(progress.percent, 0);
    });
  });

  group('DayInfo.fromJson', () {
    test('should parse valid JSON', () {
      final day = DayInfo.fromJson({
        'state': 'completed',
        'is_today': true,
      });

      expect(day.state, 'completed');
      expect(day.isToday, true);
    });

    test('should use default values when fields are missing', () {
      final day = DayInfo.fromJson({});

      expect(day.state, 'missed');
      expect(day.isToday, false);
    });

    test('should use defaults for null fields', () {
      final day = DayInfo.fromJson({
        'state': null,
        'is_today': null,
      });

      expect(day.state, 'missed');
      expect(day.isToday, false);
    });
  });

  group('WeekInfo.fromJson', () {
    test('should parse all seven days in correct order', () {
      final week = WeekInfo.fromJson({
        'mon': {'state': 'completed', 'is_today': false},
        'tue': {'state': 'completed', 'is_today': false},
        'wed': {'state': 'missed', 'is_today': true},
        'thu': {'state': 'completed', 'is_today': false},
        'fri': {'state': 'frozen', 'is_today': false},
        'sat': {'state': 'missed', 'is_today': false},
        'sun': {'state': 'completed', 'is_today': false},
      });

      expect(week.days.length, 7);

      expect(week.days[0].state, 'completed');
      expect(week.days[1].state, 'completed');
      expect(week.days[2].state, 'missed');
      expect(week.days[2].isToday, true);
      expect(week.days[3].state, 'completed');
      expect(week.days[4].state, 'frozen');
      expect(week.days[5].state, 'missed');
      expect(week.days[6].state, 'completed');
    });

    test('should default missing days', () {
      final week = WeekInfo.fromJson({});

      expect(week.days.length, 7);

      for (final day in week.days) {
        expect(day.state, 'missed');
        expect(day.isToday, false);
      }
    });
  });

  group('StreakInfo.fromJson', () {
    test('should parse valid JSON correctly', () {
      final streak = StreakInfo.fromJson({
        'current': 7,
        'effective': 8,
        'record': 15,
        'next_goal': 10,
        'freezes': 2,
        'freeze_week_start': '2026-01-12',
        'freezes_claimed': 1,
        'freezes_claims_remaining': 2,
        'can_claim_freeze': true,
        'week': {
          'mon': {'state': 'completed', 'is_today': false},
          'tue': {'state': 'completed', 'is_today': false},
          'wed': {'state': 'completed', 'is_today': true},
          'thu': {'state': 'missed', 'is_today': false},
          'fri': {'state': 'frozen', 'is_today': false},
          'sat': {'state': 'missed', 'is_today': false},
          'sun': {'state': 'completed', 'is_today': false},
        },
      });

      expect(streak.current, 7);
      expect(streak.effective, 8);
      expect(streak.record, 15);
      expect(streak.nextGoal, 10);
      expect(streak.freezes, 2);

      expect(streak.freezeWeekStart, isNotNull);

      expect(streak.freezesClaimed, 1);
      expect(streak.freezeClaimsRemaining, 2);
      expect(streak.canClaimFreeze, true);

      expect(streak.week.days.length, 7);
      expect(streak.week.days[2].isToday, true);
    });

    test('should use defaults when fields are missing', () {
      final streak = StreakInfo.fromJson({
        'week': {},
      });

      expect(streak.current, 0);
      expect(streak.effective, 0);
      expect(streak.record, 0);
      expect(streak.nextGoal, 0);
      expect(streak.freezes, 0);
      expect(streak.freezeWeekStart, isNull);
      expect(streak.freezesClaimed, 0);
      expect(streak.freezeClaimsRemaining, 0);
      expect(streak.canClaimFreeze, false);
      expect(streak.week.days.length, 7);
    });

    test('should handle null optional date', () {
      final streak = StreakInfo.fromJson({
        'freeze_week_start': null,
        'week': {},
      });

      expect(streak.freezeWeekStart, isNull);
    });

    test('should parse canClaimFreeze false', () {
      final streak = StreakInfo.fromJson({
        'can_claim_freeze': false,
        'week': {},
      });

      expect(streak.canClaimFreeze, false);
    });
  });
}
