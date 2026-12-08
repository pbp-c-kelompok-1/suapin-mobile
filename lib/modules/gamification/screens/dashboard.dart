import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/screens/badge_page.dart';
import 'package:suapin_mobile/modules/gamification/screens/landing_page.dart';
import 'package:suapin_mobile/modules/gamification/screens/level_page.dart';
import 'package:suapin_mobile/modules/gamification/screens/streak_page.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';
import 'package:suapin_mobile/modules/gamification/widgets/level_orb.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class DashboardPage extends StatefulWidget {
  final ValueChanged<int>? onOpenTab;

  const DashboardPage({super.key, this.onOpenTab});
  final ValueChanged<int>? onOpenTab;

  const DashboardPage({super.key, this.onOpenTab});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _c;

  static const Color _green = Color(0xFF16A34A);

  @override
  void initState() {
    super.initState();
    _c = DashboardController(context.read<CookieRequest>());
    _c.load();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: fredoka(15, Colors.black).fontFamily),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final profile = _c.profile;

          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Dashboard',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _c.loading ? null : () => _c.load(),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFEAF7F1),
            body: _c.loading || profile == null
                ? _c.error != null
                      ? LandingPage(onRefresh: _c.load, onAuthReturn: _c.load)
                      : const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _c.load(silent: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LevelPage(c: _c),
                              ),
                            ),
                            child: _buildProfileCard(profile),
                          ),
                          const SizedBox(height: 16),
                          _buildStreakStats(profile),
                          const SizedBox(height: 24),
                          ListTile(
                            title: const Text('Lencana Terbaru'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BadgesPage(c: _c),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildBadgesGrid(),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(GameProfile p) {
    final level = p.level.current;
    final totalXp = p.level.totalXP;
    final tier = p.level.tier;
    final xpPercent = p.level.xpProgress.percent.toDouble();
    final xpCurrent = p.level.xpProgress.current;
    final xpNeeded = p.level.xpProgress.needed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          colors: [Color.fromARGB(255, 125, 205, 200), Colors.white],
          center: Alignment.topRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LevelOrb(level: level, color: _green),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level · $tier',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalXp Total XP Terkumpul',
                      style: const TextStyle(color: Colors.black, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress Level $level',
                style: const TextStyle(color: Colors.black, fontSize: 13),
              ),
              Text(
                '$xpCurrent / $xpNeeded XP',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBar(
            percentage: xpPercent / 100,
            duration: Duration(seconds: 8),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakStats(GameProfile p) {
    final currentStreak = p.streak.effective;
    final recordStreak = p.streak.record;
    final freezes = p.streak.freezes;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StreakPage(
            onOpenMissions: () {
              Navigator.pop(context);
              widget.onOpenTab?.call(3);
            },
            c: _c,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              icon: Icons.local_fire_department,
              color: Colors.orange,
              label: 'Streak Aktif',
              value: '$currentStreak Hari',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              icon: Icons.emoji_events,
              color: Colors.amber.shade700,
              label: 'Rekor Streak',
              value: '$recordStreak Hari',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              icon: Icons.ac_unit,
              color: Colors.cyan,
              label: 'Pembeku',
              value: '$freezes Tersedia',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid() {
    if (_c.badges.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text(
          _c.badgesFailed ? 'Lencana gagal dimuat.' : 'Belum ada lencana.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    final badgesPreview = _c.badges.take(3).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: badgesPreview.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        return Medal(badge: badgesPreview[index]);
      },
    );
  }

}
