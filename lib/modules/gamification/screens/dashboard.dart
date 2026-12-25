import 'package:flutter/material.dart';
import '../../../core/widgets/tab_visibility.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';
import 'package:suapin_mobile/modules/gamification/screens/badge_page.dart';
import 'package:suapin_mobile/modules/authentication/screens/landing_screen.dart';
import 'package:suapin_mobile/modules/gamification/screens/level_page.dart';
import 'package:suapin_mobile/modules/gamification/screens/streak_page.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';
import 'package:suapin_mobile/modules/gamification/widgets/level_orb.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';
import 'package:suapin_mobile/modules/gamification/widgets/progress_bar.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<int>? onOpenTab;
  const DashboardPage({super.key, this.onOpenTab});

  @override
  Widget build(BuildContext context) => DashboardView(onOpenTab: onOpenTab);
}

class DashboardView extends StatefulWidget {
  final ValueChanged<int>? onOpenTab;
  const DashboardView({super.key, this.onOpenTab});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final DashboardController _c;
  int _lastSyncEpoch = -1;

  static const Color _green = Color(0xFF16A34A);

  @override
  void initState() {
    super.initState();
    _c = DashboardController(context.read<CookieRequest>());
    _c.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final syncEpoch = context.watch<AuthSessionNotifier>().syncEpoch;
    // Halaman yang tidak sedang dilihat sengaja tidak menyentuh
    // _lastSyncEpoch, jadi ia menarik data nanti saat tabnya dibuka,
    // bukan sekarang bersama lima halaman lain yang ikut ter-mount.
    if (!TabVisibility.of(context)) return;
    if (_lastSyncEpoch != -1 && syncEpoch != _lastSyncEpoch) {
      _c.load(silent: true);
    }
    _lastSyncEpoch = syncEpoch;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _displayName(CookieRequest request, GameProfile profile) {
    final profileName = profile.username.trim();
    if (profileName.isNotEmpty && profileName != 'Pejuang Hijau') {
      return profileName;
    }
    final raw = request.jsonData['username']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return 'Sobat Bumi';
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final request = context.watch<CookieRequest>();

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: fredoka(22, t.text).fontFamily),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final profile = _c.profile;

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.eco_rounded, color: ChC.green500),
                  ),
                  const SizedBox(width: 10),
                  Text('Suap.in', style: fredoka(22, t.text)),
                ],
              ),
              backgroundColor: t.bg,
              foregroundColor: t.text,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
                  icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
                  onPressed: () => ChScope.ctrl(context).toggle(),
                ),
                IconButton(
                  icon: Icon(Icons.refresh_rounded, color: t.text2),
                  onPressed: _c.loading ? null : () => _c.load(),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
                  child: GestureDetector(
                    onTap: () => widget.onOpenTab?.call(5),
                    child: Raise(
                      radius: 14,
                      depth: 5,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person_rounded, color: ChC.teal700, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'Profil',
                            style: nunito(12, t.text, w: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: t.bg,
            body: _c.loading || profile == null
                ? _c.error != null
                      ? LandingBody(onRefresh: _c.load, onAuthReturn: _c.load)
                      : const Center(child: CircularProgressIndicator(color: ChC.teal500))
                : RefreshIndicator(
                    color: ChC.teal500,
                    onRefresh: () => _c.load(silent: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWelcomeHero(
                            t,
                            _displayName(request, profile),
                            profile,
                          ),
                          const SizedBox(height: 18),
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
                          const SizedBox(height: 20),
                          Raise(
                            radius: 24,
                            depth: 5,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BadgesPage(c: _c),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Lencana Terbaru', style: fredoka(18, t.text)),
                                      Icon(Icons.chevron_right_rounded, color: t.text2),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildBadgesGrid(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeHero(ChT t, String username, GameProfile p) {
    return Raise(
      radius: 26,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Mascot(pose: 'menyapa', size: 84),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ChC.teal50,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${p.level.tier} · Lv ${p.level.current}',
                        style: nunito(11.5, ChC.teal700, w: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Selamat Datang,\n$username!',
                      style: fredoka(22, t.text, height: 1.15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Siap mencatat makanan rendah karbon hari ini?',
                      style: nunito(12.5, t.text2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChunkyButton(
                  label: 'Scan Makanan',
                  kind: ChBtnKind.ok,
                  small: true,
                  onPressed: () => widget.onOpenTab?.call(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChunkyButton(
                  label: 'Misi Harian',
                  kind: ChBtnKind.cta,
                  small: true,
                  onPressed: () => widget.onOpenTab?.call(3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(GameProfile p) {
    final t = ChScope.of(context);
    final level = p.level.current;
    final totalXp = p.level.totalXP;
    final tier = p.level.tier;
    final xpPercent = p.level.xpProgress.percent.toDouble();
    final xpCurrent = p.level.xpProgress.current;
    final xpNeeded = p.level.xpProgress.needed;

    return Raise(
      radius: 26,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LevelOrb(level: level, color: _green, theme: t),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level · $tier',
                      style: fredoka(20, t.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalXp Total XP Terkumpul',
                      style: nunito(13.5, t.text2, w: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: t.text2),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress Level $level',
                style: nunito(13, t.text2, w: FontWeight.w800),
              ),
              Text(
                '$xpCurrent / $xpNeeded XP',
                style: nunito(13, t.text, w: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBar(
            percentage: xpPercent / 100,
            duration: const Duration(seconds: 2),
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
              icon: Icons.local_fire_department_rounded,
              color: Colors.orange,
              label: 'Streak Aktif',
              value: '$currentStreak Hari',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              icon: Icons.emoji_events_rounded,
              color: Colors.amber.shade700,
              label: 'Rekor Streak',
              value: '$recordStreak Hari',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              icon: Icons.ac_unit_rounded,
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
    final t = ChScope.of(context);
    return Raise(
      radius: 20,
      depth: 4,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: fredoka(15, t.text),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: nunito(11.5, t.text2, w: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid() {
    if (_c.badges.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        alignment: Alignment.center,
        child: Text(
          _c.badgesFailed ? 'Lencana gagal dimuat.' : 'Belum ada lencana.',
          style: nunito(13.5, ChScope.of(context).text2),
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
        return Medal(badge: badgesPreview[index], c: _c);
      },
    );
  }
}
