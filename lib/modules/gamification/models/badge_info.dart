class BadgeInfo {
  final String name;
  final String description;
  final bool unlocked;

  const BadgeInfo({
    required this.name,
    required this.description,
    required this.unlocked,
  });

  factory BadgeInfo.fromJson(Map<String, dynamic> json) => BadgeInfo(
    name: json['name'] as String? ?? 'Lencana',
    description: json['description'] as String? ?? '',
    unlocked: json['unlocked'] as bool? ?? false,
  );

  factory BadgeInfo.fromApi(
    Map<String, dynamic> json, {
    required bool unlocked,
  }) {
    final b = (unlocked ? json['badge'] : json) as Map<String, dynamic>;
    return BadgeInfo(
      name: b['name'] as String? ?? 'Lencana',
      description: b['description'] as String? ?? '',
      unlocked: unlocked,
    );
  }
}
