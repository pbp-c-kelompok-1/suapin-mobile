import 'package:material_ui/material_ui.dart';
import 'package:suapin_mobile/modules/challenge/screens/mission_page.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/models/streak_info.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class StreakPage extends StatefulWidget {
  final DashboardController c;
  final VoidCallback? onOpenMissions;

  const StreakPage({super.key, this.onOpenMissions, required this.c});

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  static const Color _green = Color(0xFF16A34A);
  static const Color _orange = Color(0xFFF59E0B);
  static const Color _blue = Color(0xFF2F80ED);
  static const Color _red = Color(0xFFEB4848);

  static const List<String> _dayLabels = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: fredoka(15, Colors.black).fontFamily),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Streak',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: c.load),
          ],
        ),
        backgroundColor: const Color(0xFFEAF7F1),
        body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            return c.loading || c.profile == null
                ? const Center(child: CircularProgressIndicator(color: _green))
                : RefreshIndicator(
                    onRefresh: c.load,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHero(c.profile!),
                          const SizedBox(height: 16),
                          _buildWeekCard(c.profile!.streak),
                          const SizedBox(height: 16),
                          _buildGoalCard(c.profile!.streak),
                          const SizedBox(height: 16),
                          _buildFreezeCard(c.profile!.streak),
                          const SizedBox(height: 16),
                          _buildBadgesCard(
                            badges: c.badges
                                .where(
                                  (b) => b.criteriaType == 'streak_duration',
                                )
                                .toList(),
                            total:
                                c.badges
                                    .where(
                                      (b) =>
                                          b.criteriaType == 'streak_duration',
                                    )
                                    .length +
                                c.lockedBadges
                                    .where(
                                      (b) =>
                                          b.criteriaType == 'streak_duration',
                                    )
                                    .length,
                          ),
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: Colors.grey.shade200),
    boxShadow: [
      // Outer shadows
      const BoxShadow(
        color: Color(0x37000000),
        offset: Offset(5, 5),
        blurRadius: 10,
      ),
    ],
  );

  Widget _sectionHeader(String title, [String? trailing]) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      if (trailing != null)
        Text(
          trailing,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
    ],
  );

  Widget _buildHero(GameProfile p) {
    final streak = p.streak.effective;
    final active = streak > 0;

    final String title;
    final String subtitle;
    if (p.scannedToday) {
      title = 'Streak berhasil diamankan!';
      subtitle = 'Kamu sudah scan makanan hari ini. Scan lagi besok untuk mempertahankan streak.';
    } else if (active) {
      title = 'Scan satu makanan untuk menjaga streak';
      subtitle = 'Streak $streak harimu bisa hilang kalau hari ini terlewat.';
    } else {
      title = 'Mulai streak pertamamu';
      subtitle = 'Scan satu makanan hari ini, lalu ulangi setiap hari.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration.copyWith(
        gradient: const RadialGradient(
          colors: [Color(0xFFFFE292), Colors.white],
          center: Alignment.topRight,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(0.05, 0.05),
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.125),
                      ],
                      stops: const [0.9, 1.0],
                    ),
                  ),
                ),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? _orange.withValues(alpha: 0.14)
                        : Color(0xFFEAF7F1),
                  ),
                  child: Icon(
                    Icons.local_fire_department,
                    size: 54,
                    color: active ? _orange : Colors.grey.shade400,
                    shadows: active
                        ? [Shadow(blurRadius: 10, color: _orange)]
                        : [],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: active ? _orange : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$streak',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 16,
                      color: Colors.amber.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Rekor ${p.streak.record} hari',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekCard(StreakInfo streak) {
    final week = streak.week;
    final days = week.days;
    final done = days.where((d) => d.state == 'done').length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Aktivitas pekan ini', '$done/7 hari aktif'),
          const SizedBox(height: 16),
          if (days.length != 7)
            Text(
              'Data aktivitas belum tersedia.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++) _buildDay(_dayLabels[i], days[i]),
              ],
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legend(_green, 'Ada scan'),
              _legend(_blue, 'Freeze'),
              _legend(_red, 'Terlewat'),
              _legend(Colors.grey.shade300, 'Belum'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDay(String label, DayInfo day) {
    final Color color;
    final IconData? icon;
    switch (day.state) {
      case 'done':
        color = _green;
        icon = Icons.check;
      case 'freeze':
        color = _blue;
        icon = Icons.ac_unit;
      case 'missed':
        color = _red;
        icon = Icons.close;
      default: // empty_day
        color = Colors.grey.shade300;
        icon = null;
    }

    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: day.isToday
                    ? Border.all(color: Colors.black87, width: 2)
                    : null,
              ),
              child: icon == null
                  ? null
                  : Icon(icon, size: 18, color: Colors.white),
            ),

            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(0.05, 0.05),
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.25),
                  ],
                  stops: const [0.8, 1.0],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: day.isToday ? FontWeight.bold : FontWeight.w500,
            color: day.isToday ? Colors.black87 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
    ],
  );

  Widget _buildGoalCard(StreakInfo streak) {
    final current = streak.effective;
    final goal = streak.nextGoal;
    final progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
    final daysLeft = (goal - current).clamp(0, goal);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Target berikutnya', '$goal hari'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ProgressBar(
                  percentage: progress,
                  color: Colors.amber,
                  duration: Duration(seconds: 8),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$current/$goal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            daysLeft > 0
                ? 'Tinggal $daysLeft hari lagi untuk mencapai target $goal hari.'
                : 'Target tercapai, hebat!',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildFreezeCard(StreakInfo streak) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.ac_unit, color: _blue, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Streak Freeze',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kamu punya ${streak.freezes} freeze. Satu freeze menjaga streak saat kamu melewatkan satu hari.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: ChunkyButton(
                        label: 'Dapatkan dari misi',
                        kind: ChBtnKind.cta,
                        small: true,
                        onPressed: () {
                          if (widget.onOpenMissions != null) {
                            widget.onOpenMissions!();
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MissionPage(),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesCard({required List<BadgeInfo> badges, int total = 0}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Lencana streak', '${badges.length}/$total terbuka'),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final int columns = constraints.maxWidth >= 500 ? 5 : 3;

                final double spacing = 8;
                final double itemWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;

                return badges.isNotEmpty
                    ? Wrap(
                        spacing: spacing,
                        runSpacing: 20,
                        alignment: WrapAlignment.start,
                        children: [
                          for (final badge in badges)
                            SizedBox(
                              width: itemWidth,
                              child: Medal(badge: badge, c: widget.c),
                            ),
                        ],
                      )
                    : Center(child: Text('Belum ada lencana streak.'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
