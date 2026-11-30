import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const Color _green = Color(0xFF16A34A);
  static const Color _darkGreen = Color(0xFF15803D);

  bool _loading = true;
  Map<String, dynamic>? _profile;
  List<dynamic> _badges = [];

  String get _baseUrl => kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchData());
  }

  Future<void> _fetchData() async {
    final request = context.read<CookieRequest>();
    setState(() {
      _loading = true;
    });

    try {
      final res = await request.get('$_baseUrl/api/dashboard/');
      if (res is Map<String, dynamic> && res.containsKey('profile')) {
        setState(() {
          _profile = res['profile'] as Map<String, dynamic>?;
          _badges = (res['badges'] as List<dynamic>?) ?? [];
          _loading = false;
        });
        return;
      }
    } catch (_) {}

    try {
      final pRes = await request.get('$_baseUrl/api/user/game_profile/');
      final bRes = await request.get('$_baseUrl/api/badges/');
      setState(() {
        _profile = pRes is Map<String, dynamic> ? pRes : null;
        _badges = bRes is List ? bRes : [];
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _profile = {
          'username': 'Pejuang Hijau',
          'level': 3,
          'total_xp': 340,
          'current_streak': 3,
          'record_streak': 7,
          'streak_freezes': 1,
          'tier_name': 'Penjelajah Pangan',
          'xp_percentage': 40,
          'xp_current': 40,
          'xp_needed': 100,
          'badges_count': 3,
        };
        _badges = [
          {'name': 'Scan Pertama', 'description': 'Melakukan scan makanan pertama kali', 'icon': 'camera_alt', 'unlocked': true},
          {'name': 'Hemat Karbon', 'description': 'Makan di bawah 1kg CO2 dalam sehari', 'icon': 'eco', 'unlocked': true},
          {'name': 'Streak 3 Hari', 'description': 'Mencatat makanan 3 hari berturut-turut', 'icon': 'local_fire_department', 'unlocked': true},
          {'name': 'Kolektor Sayur', 'description': 'Mencatat 5 porsi sayuran lokal', 'icon': 'spa', 'unlocked': false},
          {'name': 'Pejuang Kampus', 'description': 'Bantu kampusmu masuk peringkat teratas', 'icon': 'school', 'unlocked': false},
        ];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gamifikasi & Level', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchData,
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileCard(),
                    const SizedBox(height: 16),
                    _buildStreakStats(),
                    const SizedBox(height: 24),
                    Text(
                      'Koleksi Lencana (${_badges.where((b) => b['unlocked'] == true).length}/${_badges.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildBadgesGrid(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProfileCard() {
    final p = _profile ?? {};
    final level = p['level'] ?? 1;
    final totalXp = p['total_xp'] ?? 0;
    final tier = p['tier_name'] ?? 'Pemula Sadar';
    final xpPercent = (p['xp_percentage'] as num?)?.toDouble() ?? 0.0;
    final xpCurrent = p['xp_current'] ?? 0;
    final xpNeeded = p['xp_needed'] ?? 100;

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
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Icon(Icons.military_tech, color: Colors.amberAccent, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level · $tier',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalXp Total XP Terkumpul',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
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
              Text('Progress Level $level', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              Text('$xpCurrent / $xpNeeded XP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (xpPercent / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakStats() {
    final p = _profile ?? {};
    final currentStreak = p['current_streak'] ?? 0;
    final recordStreak = p['record_streak'] ?? 0;
    final freezes = p['streak_freezes'] ?? 0;

    return Row(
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
    );
  }

  Widget _statCard({required IconData icon, required Color color, required String label, required String value}) {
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
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid() {
    if (_badges.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text('Belum ada lencana.', style: TextStyle(color: Colors.grey.shade600)),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final b = _badges[index] as Map<String, dynamic>;
        final bool unlocked = b['unlocked'] == true;
        final name = b['name'] ?? 'Lencana';
        final desc = b['description'] ?? '';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: unlocked ? _green.withValues(alpha: 0.5) : Colors.grey.shade200,
              width: unlocked ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: unlocked ? _green.withValues(alpha: 0.12) : Colors.grey.shade100,
                child: Icon(
                  unlocked ? Icons.verified : Icons.lock_outline,
                  color: unlocked ? _green : Colors.grey.shade400,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: unlocked ? Colors.black87 : Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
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
