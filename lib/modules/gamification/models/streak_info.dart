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
    return StreakInfo(
      current: json['current'],
      effective: json['effective'],
      record: json['record'],
      nextGoal: json['nextGoal'],
      freezes: json['freezes'],
      freezesClaimed: json['freezes_claimed'],
      freezeClaimsRemaining: json['freeze_claims_remaining'],
      canClaimFreeze: json['can_claim_freeze'],
    );
  }
}
