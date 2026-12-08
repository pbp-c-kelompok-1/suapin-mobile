import 'package:material_ui/material_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';

class Parser {

    static final Map<String, IconData> _icon = {
    'camera': Icons.camera_alt,
    'flame': Icons.local_fire_department,
    'leaf': Icons.eco,
    'trophy': Icons.emoji_events,
    'star': Icons.star,
    'target': Icons.track_changes,
    'gift': Icons.card_giftcard,
    'bell': Icons.notifications,
    'check': Icons.check_circle,
    'chart': Icons.bar_chart,
    'user': Icons.person,
    'home': Icons.home,
  };

  static List<String> get iconNames => _icon.keys.toList();
  
  static final Map<String, BadgeMaterial> _mat = {
    'bronze': BadgeMaterial.bronze,
    'silver': BadgeMaterial.silver,
    'gold': BadgeMaterial.gold,
  };

  static int? toInt(dynamic val) {
    try {
      return (val as num?)?.toInt();
    } catch (_) {
      return null;
    }
  }

  static String? toStr(dynamic val) {
    try {
      return val as String?;
    } catch (_) {
      return null;
    }
  }

  static bool? toBool(dynamic val) {
    try {
      return val as bool?;
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic>? toMap(dynamic val) {
    try {
      return val as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  static DateTime? toDate(dynamic val) {
    try {
      return val is String ? DateTime.tryParse(val) : null;
    } catch (_) {
      return null;
    }
  }

  static IconData? toIcon(dynamic val) {
    try {
      String raw = val is String ? val : '';
      return _icon[raw];
    } catch (_) {
      return null;
    }
  }

  static BadgeMaterial? toMaterial(dynamic val) {
    try {
      String raw = val is String ? val : '';
      return _mat[raw];
    } catch (_) {
      return null;
    }
  }
}
