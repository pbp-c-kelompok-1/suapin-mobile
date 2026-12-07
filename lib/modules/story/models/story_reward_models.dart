class StoryReward {
  final int? id;
  final String code;
  final String title;
  final String kind;
  final int target;
  final int xp;
  final String status;
  final int current;
  final double percent;
  final String label;

  const StoryReward({
    required this.id,
    required this.code,
    required this.title,
    required this.kind,
    required this.target,
    required this.xp,
    required this.status,
    required this.current,
    required this.percent,
    required this.label,
  });

  factory StoryReward.fromJson(Map<String, dynamic> json) {
    return StoryReward(
      id: json['id'] as int?,
      code: json['code'] as String,
      title: json['title'] as String,
      kind: json['kind'] as String,
      target: json['target'] as int,
      xp: json['xp'] as int,
      status: json['status'] as String,
      current: json['current'] as int,
      percent: (json['percent'] as num).toDouble(),
      label: json['label'] as String,
    );
  }

  bool get isLocked => status == 'locked';

  bool get isAvailable => status == 'available';

  bool get isClaimed => status == 'claimed';

  double get progress => (percent / 100).clamp(0.0, 1.0).toDouble();
}

class StoryRewardCatalog {
  final int level;
  final int totalXp;
  final int availableCount;
  final int claimedCount;
  final int earnedCount;
  final String csrfToken;
  final List<StoryReward> milestones;

  const StoryRewardCatalog({
    required this.level,
    required this.totalXp,
    required this.availableCount,
    required this.claimedCount,
    required this.earnedCount,
    required this.csrfToken,
    required this.milestones,
  });

  factory StoryRewardCatalog.fromJson(Map<String, dynamic> json) {
    return StoryRewardCatalog(
      level: json['level'] as int,
      totalXp: json['total_xp'] as int,
      availableCount: json['available_count'] as int,
      claimedCount: json['claimed_count'] as int,
      earnedCount: json['earned_count'] as int,
      csrfToken: json['csrf_token'] as String,
      milestones: (json['milestones'] as List)
          .map(
            (item) =>
                StoryReward.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}
