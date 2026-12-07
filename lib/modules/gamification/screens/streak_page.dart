import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/config/api_config.dart';
import 'package:suapin_mobile/modules/challenge/screens/mission_page.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/models/streak_info.dart';
import 'package:suapin_mobile/modules/gamification/services/badge_service.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class StreakPage extends StatefulWidget {
  final VoidCallback? onOpenMissions;

  const StreakPage({super.key, this.onOpenMissions});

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

  bool _loading = true;
  bool _offline = false;
  GameProfile? _profile;
  BadgeService? _badgeService;
  List<BadgeInfo>? _badges;
  int? _totalBadges;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchData());
  }

  Future<void> _fetchData() async {
    final request = context.read<CookieRequest>();
    setState(() => _loading = true);
    try {
      final res = await request.get(
        ApiConfig.endpoint('/gamification/api/user/game_profile/'),
      );

      _badgeService = BadgeService(request);
      final badgeRes = await _badgeService!.fetchBadges();

      if (res is! Map<String, dynamic> || res.containsKey('detail')) {
        throw const FormatException('not logged in');
      }
      if (!mounted) return;
      setState(() {
        _profile = GameProfile.fromJson(res);
        _badges = badgeRes.unlocked
            .where((b) => b.criteriaType == 'streak_duration')
            .toList();
        _totalBadges = _badges!.length + badgeRes.locked.where((b) => b.criteriaType == 'streak_duration').length;
        _offline = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _profile = _fallbackProfile;
        _offline = true;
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
      'tier': 'Pemula Sadar',
      'total_xp': 340,
      'is_max': false,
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
      'week': {
        'mon': {'state': 'done', 'is_today': false},
        'tue': {'state': 'done', 'is_today': false},
        'wed': {'state': 'freeze', 'is_today': false},
        'thu': {'state': 'done', 'is_today': true},
        'fri': {'state': 'empty_day', 'is_today': false},
        'sat': {'state': 'empty_day', 'is_today': false},
        'sun': {'state': 'empty_day', 'is_today': false},
      },
    },
  });

  @override
  Widget build(BuildContext context) {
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
            IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchData),
          ],
        ),
        backgroundColor: const Color(0xFFEAF7F1),
        body: _loading || _profile == null
            ? const Center(child: CircularProgressIndicator(color: _green))
            : RefreshIndicator(
                onRefresh: _fetchData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_offline) _buildOfflineBanner(),
                      _buildHero(_profile!),
                      const SizedBox(height: 16),
                      _buildWeekCard(_profile!.streak),
                      const SizedBox(height: 16),
                      _buildGoalCard(_profile!.streak),
                      const SizedBox(height: 16),
                      _buildFreezeCard(_profile!.streak),
                      const SizedBox(height: 16),
                      _buildBadgesCard(),
                    ],
                  ),
                ),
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

  Widget _buildOfflineBanner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3D6),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Text(
      'Server belum terhubung, menampilkan data contoh.',
      style: TextStyle(fontSize: 12),
    ),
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
    final days = week?.days ?? const <DayInfo>[];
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MissionPage(),
                            ),
                          );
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

  Widget _buildBadgesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            'Lencana streak',
            _badges != null ? '${_badges!.length}/$_totalBadges terbuka' : '0/0',
          ),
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

                return _badges != null && _badges!.isNotEmpty ? Wrap(
                  spacing: spacing,
                  runSpacing: 20,
                  alignment: WrapAlignment.start,
                  children: [
                    for (final badge in _badges ?? [])
                      SizedBox(
                        width: itemWidth,
                        child: Medal(badge: badge),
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
