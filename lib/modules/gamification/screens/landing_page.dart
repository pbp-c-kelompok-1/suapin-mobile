import 'package:material_ui/material_ui.dart';
import 'package:suapin_mobile/modules/authentication/screens/login_screen.dart';
import 'package:suapin_mobile/modules/authentication/screens/register_screen.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_common.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

/// Tampilan dashboard untuk user yang belum login. Padanan bagian `{% else %}` di
/// templates/gamification/dashboard.html: topbar, hero (maskot + judul + tombol),
/// lalu tiga kartu fitur.
class LandingPage extends StatelessWidget {
  /// Tarik-untuk-refresh.
  final Future<void> Function() onRefresh;

  /// Dipanggil setelah halaman Masuk / Daftar ditutup, supaya dashboard dimuat ulang.
  final VoidCallback onAuthReturn;

  const LandingPage({
    super.key,
    required this.onRefresh,
    required this.onAuthReturn,
  });

  Future<void> _open(BuildContext context, Widget screen) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    onAuthReturn();
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);

    return RefreshIndicator(
      color: ChC.teal500,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const ChTopBar(title: 'Suap.in'),

          // ---- hero ----
          Raise(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
            child: Column(
              children: [
                const Mascot(pose: 'menyapa', size: 132),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: t.isDark
                        ? ChC.teal500.withValues(alpha: 0.18)
                        : ChC.teal50,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Untuk mahasiswa yang peduli bumi',
                    style: nunito(
                      13,
                      t.isDark ? ChC.teal300 : ChC.teal700,
                      w: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    style: fredoka(32, t.text, height: 1.15),
                    children: [
                      const TextSpan(text: 'Foto makananmu,\n'),
                      TextSpan(
                        text: 'jaga bumiku.',
                        style: TextStyle(color: t.cta),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Text(
                  'Suap.in menghitung jejak karbon dari tiap suapan lewat satu foto. '
                  'Kumpulkan streak, naik level, dan bersaing sehat dengan teman sekampus.',
                  textAlign: TextAlign.center,
                  style: nunito(14.4, t.text2, w: FontWeight.w700, height: 1.5),
                ),
                const SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    ChunkyButton(
                      label: 'Daftar gratis',
                      onPressed: () => _open(context, const RegisterScreen()),
                    ),
                    ChunkyButton(
                      label: 'Masuk',
                      kind: ChBtnKind.ghost,
                      onPressed: () => _open(context, const LoginScreen()),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ---- fitur ----
          _feature(t, 'scan', 'AI Food Scanner',
              'Semua item terdeteksi dari satu foto.'),
          const SizedBox(height: 14),
          _feature(t, 'flame', 'Streak & Level',
              'Konsisten setiap hari, naik level.'),
          const SizedBox(height: 14),
          _feature(t, 'trophy', 'Leaderboard Kampus',
              'Adu emisi terendah antar universitas.'),
        ],
      ),
    );
  }

  Widget _feature(ChT t, String icon, String title, String text) {
    return Raise(
      depth: 5,
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: ChC.teal500,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: ChC.teal700, offset: Offset(0, 4)),
              ],
            ),
            child: Center(child: ChIcon(icon, size: 24, color: Colors.white)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: nunito(15.2, t.text, w: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(text, style: nunito(13.6, t.text2, w: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}