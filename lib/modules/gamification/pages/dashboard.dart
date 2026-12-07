import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/core/config/api_config.dart';
import 'package:suapin_mobile/modules/gamification/pages/level_page.dart';
import 'package:suapin_mobile/modules/gamification/pages/streak_page.dart';
import 'package:suapin_mobile/modules/gamification/widgets/level_orb.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const Color _green = Color(0xFF16A34A);
  static const Color _darkGreen = Color(0xFF15803D);

  bool _loading = true;
  GameProfile? _profile;
  List<BadgeInfo> _badges = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchData());
  }

  Future<void> _fetchData() async {
    final request = context.read<CookieRequest>();
    setState(() => _loading = true);
    try {
      final pRes = await request.get(
        ApiConfig.endpoint('/gamification/api/user/game_profile/'),
      );

      final bRes = await request.get(
        ApiConfig.endpoint('/gamification/api/user/badges/'),
      );

      if (pRes is! Map<String, dynamic> || pRes.containsKey('detail')) {
        throw const FormatException('not logged in');
      }

      final b = bRes as Map<String, dynamic>;
      final badges = [
        for (final x in b['unlocked'] as List)
          BadgeInfo.fromApi(x as Map<String, dynamic>, unlocked: true),
        for (final x in b['locked'] as List)
          BadgeInfo.fromApi(x as Map<String, dynamic>, unlocked: false),
      ];

      if (!mounted) return;
      setState(() {
        _profile = GameProfile.fromJson(pRes);
        _badges = badges;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _profile = _fallbackProfile;
        _badges = _fallbackBadges;
        _loading = false;
      });
    }
  }

  static final GameProfile _fallbackProfile = GameProfile.fromJson({
    'id': 0,
    'user_id': 0,
    'username': 'Pejuang Hijau',
    'scanned_today': false,
    'level': {
      'current': 3,
      'tier': 'Penjelajah Pangan',
      'total_xp': 340,
      'is_max': false,
      'next_tier': null,
      'xp_progress': {'current': 40, 'needed': 100, 'percent': 40},
      'xp_to_next': 60,
    },
    'streak': {
      'current': 3,
      'effective': 3,
      'record': 7,
      'next_goal': 7,
      'freezes': 1,
      'freezes_claimed': 0,
      'freezes_claims_remaining': 2,
      'can_claim_freeze': true,
    },
  });

  static const List<BadgeInfo> _fallbackBadges = [
    BadgeInfo(
      name: 'Scan Pertama',
      description: 'Melakukan scan makanan pertama kali',
      unlocked: true,
      icon: Icons.camera_alt,
      material: BadgeMaterial.bronze,
    ),
    BadgeInfo(
      name: 'Hemat Karbon',
      description: 'Makan di bawah 1kg CO2 dalam sehari',
      unlocked: true,
      icon: Icons.fastfood_rounded,
      material: BadgeMaterial.silver,
    ),
    BadgeInfo(
      name: 'Streak 3 Hari',
      description: 'Mencatat makanan 3 hari berturut-turut',
      unlocked: true,
      icon: Icons.local_fire_department,
      material: BadgeMaterial.silver,
    ),
    BadgeInfo(
      name: 'Kolektor Sayur',
      description: 'Mencatat 5 porsi sayuran lokal',
      unlocked: false,
      icon: Icons.forest_outlined,
      material: BadgeMaterial.silver,
    ),
    BadgeInfo(
      name: 'Pejuang Kampus',
      description: 'Bantu kampusmu masuk peringkat teratas',
      unlocked: false,
      icon: Icons.cast_for_education,
      material: BadgeMaterial.gold,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gamifikasi & Level',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchData),
        ],
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: _loading || _profile == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LevelPage()),
                      ),
                      child: _buildProfileCard(_profile!),
                    ),
                    const SizedBox(height: 16),
                    _buildStreakStats(_profile!),
                    const SizedBox(height: 24),
                    Text(
                      'Koleksi Lencana (${_badges.where((b) => b.unlocked).length}/${_badges.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildBadgesGrid(),
                  ],
                ),
              ),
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
        gradient: const LinearGradient(
          colors: [_green, _darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
              LevelOrb(number: level),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level · $tier',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalXp Total XP Terkumpul',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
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
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '$xpCurrent / $xpNeeded XP',
                style: const TextStyle(
                  color: Colors.white,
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

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StreakPage()),
            ),
            child: _statCard(
              icon: Icons.local_fire_department,
              color: Colors.orange,
              label: 'Streak Aktif',
              value: '$currentStreak Hari',
            ),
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
    if (_badges.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text(
          'Belum ada lencana.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 items per row
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.72, // Taller cards
      ),
      itemBuilder: (context, index) {
        final b = _badges[index];
        final bool unlocked = b.unlocked;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: unlocked
                  ? _green.withValues(alpha: 0.5)
                  : Colors.grey.shade200,
              width: unlocked ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Medal(icon: b.icon, material: b.material, unlocked: b.unlocked),
              const SizedBox(height: 8),
              Text(
                b.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: unlocked ? Colors.black87 : Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                b.description,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
