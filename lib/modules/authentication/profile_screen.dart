import 'package:flutter/material.dart';
import '../../core/widgets/tab_visibility.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'models/user_profile.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  bool _isLoading = true;
  int _lastSyncEpoch = -1;

  @override
  void initState() {
    super.initState();
    _loadProfile();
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
      _loadProfile(silent: true);
    }
    _lastSyncEpoch = syncEpoch;
  }

  Future<void> _loadProfile({bool silent = false}) async {
    if (!silent) {
      setState(() => _isLoading = true);
    }
    final request = context.read<CookieRequest>();
    await request.init();
    final auth = AuthService(request);

    final p = await auth.getProfile();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _isLoading = false;
    });
  }

  Future<void> _handleLogout() async {
    final t = ChScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Konfirmasi Keluar', style: fredoka(20, t.text)),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun Suap.in?',
          style: nunito(14, t.text2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: nunito(14, t.text2, w: FontWeight.w800)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ChC.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Keluar', style: fredoka(14, Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final request = context.read<CookieRequest>();
      final auth = AuthService(request);
      await auth.logout();
      if (!mounted) return;
      context.read<AuthSessionNotifier>().notifyAuthChanged();
      await _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil keluar dari akun.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _getAvatarTier(int level) {
    if (level >= 10) return 'Pohon Rindang (Lvl $level)';
    if (level >= 5) return 'Batang Kuat (Lvl $level)';
    if (level >= 3) return 'Tunas Hijau (Lvl $level)';
    return 'Benih Harapan (Lvl $level)';
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final request = context.watch<CookieRequest>();
    final isLoggedIn = request.loggedIn;

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('Profil Pengguna', style: fredoka(24, t.text)),
        actions: [
          IconButton(
            tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
            icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
            onPressed: () => ChScope.ctrl(context).toggle(),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: t.text2),
            tooltip: 'Segarkan data',
            onPressed: _loadProfile,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: ChC.teal500,
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: _isLoading
              ? const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator(color: ChC.teal500)),
                )
              : isLoggedIn && _profile != null
                  ? _buildLoggedInView(t, _profile!)
                  : _buildLoggedOutView(t),
        ),
      ),
    );
  }

  Widget _buildLoggedInView(ChT t, UserProfile p) {
    final totalKg = (p.totalCo2Grams / 1000).toStringAsFixed(1);

    return Column(
      children: [
        Raise(
          radius: 26,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Mascot(pose: 'bangga', size: 110),
              const SizedBox(height: 12),
              Text(p.username, style: fredoka(24, t.text)),
              const SizedBox(height: 4),
              Text(
                '${p.email.isNotEmpty ? p.email : 'Pengguna Suap.in'} • ${p.campus ?? 'Universitas Indonesia'}',
                textAlign: TextAlign.center,
                style: nunito(13, t.text2),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: ChC.green50,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'Avatar: ${_getAvatarTier(p.level)}',
                  style: nunito(12.5, ChC.green700, w: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(t, 'Total Emisi', '$totalKg kg', '${p.scanCount} scan', Icons.cloud_outlined, ChC.teal600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(t, 'Streak', '${p.streak} Hari', 'Konsistensi', Icons.local_fire_department_rounded, ChC.warn),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(t, 'Total XP', '${p.totalXp} XP', 'Level ${p.level}', Icons.bolt_rounded, ChC.blue500),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Raise(
          radius: 24,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: ChC.green500),
                title: Text('Total Makanan Dipindai', style: nunito(14, t.text, w: FontWeight.w800)),
                trailing: Text('${p.scanCount} kali', style: fredoka(15, t.text)),
              ),
              Divider(height: 1, color: t.border),
              ListTile(
                leading: const Icon(Icons.calendar_today_outlined, color: ChC.blue500),
                title: Text('Hari Aktif Mencatat', style: nunito(14, t.text, w: FontWeight.w800)),
                trailing: Text('${p.activeDays} hari', style: fredoka(15, t.text)),
              ),
              Divider(height: 1, color: t.border),
              ListTile(
                leading: const Icon(Icons.school_outlined, color: ChC.teal600),
                title: Text('Afiliasi Kampus', style: nunito(14, t.text, w: FontWeight.w800)),
                subtitle: Text(p.campus ?? 'Universitas Indonesia', style: nunito(12.5, t.text2)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ChunkyButton(
            label: 'Keluar Akun',
            kind: ChBtnKind.ghost,
            onPressed: _handleLogout,
          ),
        ),
      ],
    );
  }

  Widget _buildLoggedOutView(ChT t) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Raise(
              radius: 26,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Mascot(pose: 'menyapa', size: 100),
                  ),
                  const SizedBox(height: 14),
                  Text('Belum Masuk Akun', style: fredoka(22, t.text)),
                  const SizedBox(height: 8),
                  Text(
                    'Masuk untuk menyinkronkan jejak karbon makanan, level avatar, dan perolehan badge kamu ke server.',
                    textAlign: TextAlign.center,
                    style: nunito(13.5, t.text2),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: ChunkyButton(
                          label: 'Masuk',
                          kind: ChBtnKind.cta,
                          onPressed: () async {
                            final ok = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                            if (ok == true) _loadProfile();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChunkyButton(
                          label: 'Daftar',
                          kind: ChBtnKind.ok,
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            );
                            _loadProfile();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Raise(
              radius: 20,
              depth: 4,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: ChC.teal600),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Masuk menggunakan akun web Suap.in kamu untuk melihat statistik dan progres secara sinkron.',
                      style: nunito(12.5, t.text2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    ChT t,
    String label,
    String value,
    String subtitle,
    IconData icon,
    Color iconColor,
  ) {
    return Raise(
      radius: 20,
      depth: 4,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 8),
          Text(value, style: fredoka(16, t.text)),
          const SizedBox(height: 2),
          Text(label, style: nunito(11.5, t.text, w: FontWeight.w800)),
          Text(subtitle, style: nunito(10.5, t.text2)),
        ],
      ),
    );
  }
}
