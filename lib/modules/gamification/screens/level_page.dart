import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/config/api_config.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/widgets/level_orb.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class LevelPage extends StatefulWidget {
  const LevelPage({super.key});

  @override
  State<LevelPage> createState() => _LevelPageState();
}

enum _TierState { reached, current, locked }

class _Tier {
  final String name;
  final int minLevel;
  final int? maxLevel; // null = tanpa batas atas
  final IconData icon;
  final Color color;

  const _Tier({
    required this.name,
    required this.minLevel,
    required this.maxLevel,
    required this.icon,
    required this.color,
  });

  String get range =>
      maxLevel == null ? 'Level $minLevel+' : 'Level $minLevel – $maxLevel';

  _TierState stateFor(int level) {
    if (maxLevel != null && level > maxLevel!) return _TierState.reached;
    if (level >= minLevel) return _TierState.current;
    return _TierState.locked;
  }

  double progressFor(int level) {
    switch (stateFor(level)) {
      case _TierState.reached:
        return 1.0;
      case _TierState.current:
        if (maxLevel == null) return 1.0;
        return ((level - minLevel) / (maxLevel! + 1 - minLevel)).clamp(
          0.0,
          1.0,
        );
      case _TierState.locked:
        return ((level - 1) / (minLevel - 1)).clamp(0.0, 1.0);
    }
  }
}

class _LevelPageState extends State<LevelPage> {
  static const Color _green = Color(0xFF16A34A);
  static const Color _darkGreen = Color(0xFF15803D);

  static const List<_Tier> _tiers = [
    _Tier(
      name: 'Pemula Sadar',
      minLevel: 1,
      maxLevel: 9,
      icon: Icons.eco,
      color: Color(0xFF0DA69B),
    ),
    _Tier(
      name: 'Pejuang Hijau',
      minLevel: 10,
      maxLevel: 19,
      icon: Icons.grass,
      color: Color(0xFF1EA854),
    ),
    _Tier(
      name: 'Guardian Bumi',
      minLevel: 20,
      maxLevel: 34,
      icon: Icons.park,
      color: Color(0xFF7CB518),
    ),
    _Tier(
      name: 'Legenda Lestari',
      minLevel: 35,
      maxLevel: null,
      icon: Icons.public,
      color: Color(0xFFF5A623),
    ),
  ];

  bool _loading = true;
  bool _offline = false;
  GameProfile? _profile;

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
      if (res is! Map<String, dynamic> || res.containsKey('detail')) {
        throw const FormatException('not logged in');
      }
      if (!mounted) return;
      setState(() {
        _profile = GameProfile.fromJson(res);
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
      'next_tier': null,
      'xp_progress': {'current': 40, 'needed': 100, 'percent': 40},
      'xp_to_next': 60,
    },
    'streak': {'current': 3, 'effective': 3, 'record': 7, 'next_goal': 7},
  });

  _Tier _tierForLevel(int level) =>
      _tiers.lastWhere((t) => level >= t.minLevel, orElse: () => _tiers.first);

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
            'Level & XP',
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
                      _buildHeader(_profile!),
                      const SizedBox(height: 24),
                      _buildPathTitle(_profile!.level.current),
                      const SizedBox(height: 12),
                      _buildTierPath(_profile!.level.current),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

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

  Widget _buildHeader(GameProfile p) {
    final level = p.level.current;
    final tier = _tierForLevel(level);
    final isMax = p.level.isMax;
    final xp = p.level.xpProgress;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          colors: [Color(0xFF7DCDC8), Colors.white],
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
              LevelOrb(level: level, color: tier.color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.name,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.level.totalXP} Total XP Terkumpul',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isMax ? 'Kamu sudah mencapai level tertinggi!' : '',
                      style: const TextStyle(
                        color: Colors.teal,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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
                style: const TextStyle(color: Colors.black, fontSize: 13),
              ),
              Text(
                isMax ? 'MAX' : '${xp.current} / ${xp.needed} XP',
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
            percentage: xp.percent / 100,
            duration: const Duration(seconds: 8),
          ),
        ],
      ),
    );
  }

  Widget _buildPathTitle(int level) {
    final reached = _tiers
        .where((t) => t.stateFor(level) != _TierState.locked)
        .length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Jalur Tier',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          '$reached/${_tiers.length} tercapai',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildTierPath(int level) {
    return Column(
      children: [
        for (var i = 0; i < _tiers.length; i++)
          _buildTierRow(
            tier: _tiers[i],
            level: level,
            isFirst: i == 0,
            isLast: i == _tiers.length - 1,
            lineActive: _tiers[i].stateFor(level) == _TierState.reached,
          ),
      ],
    );
  }

  Widget _buildTierRow({
    required _Tier tier,
    required int level,
    required bool isFirst,
    required bool isLast,
    required bool lineActive,
  }) {
    final state = tier.stateFor(level);
    final locked = state == _TierState.locked;
    final nodeColor = locked ? Colors.grey.shade400 : tier.color;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                if (!isLast)
                  Positioned(
                    top: 50,
                    bottom: -20,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: lineActive ? _green : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(top: 18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: locked ? Colors.grey.shade100 : nodeColor,
                    border: Border.all(
                      color: nodeColor,
                      width: state == _TierState.current ? 3 : 2,
                    ),
                    boxShadow: locked
                        ? []
                        : [
                            BoxShadow(
                              color: tier.color.withAlpha(125),
                              blurRadius: 10,
                            ),
                          ],
                  ),
                  child: Icon(
                    locked
                        ? Icons.lock
                        : state == _TierState.reached
                        ? Icons.check
                        : tier.icon,
                    size: 20,
                    color: locked ? Colors.grey.shade500 : Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12, top: 8),
              child: _buildTierCard(tier, level, state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierCard(_Tier tier, int level, _TierState state) {
    final locked = state == _TierState.locked;
    final current = state == _TierState.current;
    final progress = tier.progressFor(level);
    final percent = (progress * 100).round();
    final accent = locked ? Colors.grey.shade400 : tier.color;

    final String progressLabel;
    switch (state) {
      case _TierState.reached:
        progressLabel = 'Tier selesai';
      case _TierState.current:
        progressLabel = tier.maxLevel == null
            ? 'Tier tertinggi'
            : '${tier.maxLevel! + 1 - level} level lagi ke tier berikutnya';
      case _TierState.locked:
        progressLabel = '${tier.minLevel - level} level lagi';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: locked ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: current ? tier.color : Colors.grey.shade200,
          width: current ? 2 : 1,
        ),
        boxShadow: [
          // Outer shadows
          const BoxShadow(
            color: Color(0x37000000),
            offset: Offset(5, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: locked ? Colors.grey.shade500 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tier.range,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(state, tier.color),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  progressLabel,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: locked ? Colors.grey.shade500 : Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(_TierState state, Color color) {
    final String label;
    final IconData icon;
    final Color fg;
    final Color bg = Colors.white;
    switch (state) {
      case _TierState.reached:
        label = 'Tercapai';
        icon = Icons.check_circle_outline;
        fg = const Color(0xFF166534);
      case _TierState.current:
        label = 'Sekarang';
        icon = Icons.local_fire_department;
        fg = Colors.amber;
      case _TierState.locked:
        label = 'Terkunci';
        icon = Icons.lock_outline;
        fg = Colors.grey.shade600;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          // Outer shadows
          const BoxShadow(
            color: Color(0x37000000),
            offset: Offset(5, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
