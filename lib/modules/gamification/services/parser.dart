class Parser {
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
}
