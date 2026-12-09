import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';

class Medal extends StatelessWidget {
  final double size;
  final BadgeInfo badge;
  final DashboardController c;
  static const Color _green = Color(0xFF16A34A);

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  const Medal({
    super.key,
    this.size = 80,
    required this.badge,
    required this.c,
  });

  String _typeLabel(String criteriaType) => switch (criteriaType) {
    'scan_amount' => 'Scan',
    'streak_duration' => 'Streak',
    _ => 'Lencana',
  };

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  Color toGrayscale(Color color) {
    final luminance = color.computeLuminance();

    return Color.fromRGBO(
      (luminance * 255).round(),
      (luminance * 255).round(),
      (luminance * 255).round(),
      0.25,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return SizedBox(
      width: size + 8,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showBadgeDialog(badge, context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: buildMedal(badge: badge, size: size),
              ),
              const SizedBox(height: 10),
              Text(
                badge.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: badge.unlocked ? t.text : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMedal({required BadgeInfo badge, double size = 80}) {
    final Color base = badge.unlocked
        ? badge.material.baseColor
        : toGrayscale(badge.material.baseColor);
    final Color shine = badge.unlocked
        ? badge.material.shineColor
        : toGrayscale(badge.material.shineColor);
    final Color shadow = badge.unlocked
        ? badge.material.shadowColor
        : toGrayscale(badge.material.shadowColor);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE0E5EC),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD5DAE1), Color(0xFFE8EDF4)],
        ),
        boxShadow: [
          // Outer shadows
          BoxShadow(color: shadow, offset: Offset(0, 5), blurRadius: 0.0),
        ],
      ),
      child: Stack(
        children: [
          // Inner shadow simulation
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  base,
                  base,

                  shine,
                  shine,

                  base,
                  base,

                  shine,
                  shine,

                  base,
                  base,
                ],
                stops: [
                  0.0,
                  0.25,
                  0.25,
                  0.38, // First stripe

                  0.43,
                  0.55,

                  0.55,
                  0.60, // Second stripe

                  0.65,
                  1.0,
                ],
              ),
            ),
          ),
          // Centered number
          Center(
            child: Icon(badge.icon, size: size / 2, color: shadow),
          ),
        ],
      ),
    );
  }

  void _snack(
    String message, {
    bool error = false,
    required BuildContext context,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: error ? Colors.red.shade700 : _green,
        ),
      );
  }

  void _showBadgeDialog(BadgeInfo badge, BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildMedal(badge: badge, size: 96),
              const SizedBox(height: 16),
              Text(
                badge.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _typeLabel(badge.criteriaType),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                badge.description.isEmpty
                    ? 'Belum ada deskripsi.'
                    : badge.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    badge.unlocked ? Icons.check_circle : Icons.lock_outline,
                    size: 16,
                    color: badge.unlocked ? _green : Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      badge.unlocked
                          ? (badge.earnedAt != null
                                ? 'Diperoleh pada ${_formatDate(badge.earnedAt!)}'
                                : 'Sudah diperoleh')
                          : 'Belum terbuka',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: badge.unlocked
                            ? const Color(0xFF166534)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _green),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ),
              if (c.profile != null && c.profile!.isStaff) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      await c.deleteBadge(badge.code);

                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                      _snack('Lencana berhasil dihapus.', context: context);

                      await c.load();
                    },
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
