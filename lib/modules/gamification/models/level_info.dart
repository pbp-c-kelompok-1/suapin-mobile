class LevelInfo {
  final int current;
  final String tier;
  final int totalXP;
  final bool isMax;
  final Map<String, dynamic>? _nextTier;
  final Map<String, int> _xpProgress;
  final int xpToNext;

  LevelInfo({
    required this.current,
    required this.tier,
    required this.totalXP,
    required this.isMax,
    required this._nextTier,
    required this._xpProgress,
    required this.xpToNext,
  });

  factory LevelInfo.fromJson(Map<String, dynamic> json) {
    return LevelInfo(
      current: json['current'],
      tier: json['tier'],
      totalXP: json['total_xp'],
      isMax: json['is_max'],
      nextTier: json['next_tear'],
      xpProgress: json['xp_progress'],
      xpToNext: json['xp_to_next']
    );
  }
}
