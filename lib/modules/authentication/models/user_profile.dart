class UserProfile {
  final String username;
  final String email;
  final String? campus;
  final int scanCount;
  final int totalCo2Grams;
  final int activeDays;
  final int level;
  final int streak;
  final int totalXp;

  UserProfile({
    required this.username,
    required this.email,
    this.campus,
    required this.scanCount,
    required this.totalCo2Grams,
    required this.activeDays,
    required this.level,
    required this.streak,
    required this.totalXp,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      username: json['username'] as String? ?? 'Pengguna',
      email: json['email'] as String? ?? '',
      campus: json['campus'] as String?,
      scanCount: (json['scan_count'] as num?)?.toInt() ?? 0,
      totalCo2Grams: (json['total_co2_grams'] as num?)?.toInt() ?? 0,
      activeDays: (json['active_days'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      totalXp: (json['total_xp'] as num?)?.toInt() ?? 0,
    );
  }
}
