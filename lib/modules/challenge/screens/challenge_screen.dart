import 'package:flutter/material.dart';
import '../../../core/widgets/tab_visibility.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/authentication/screens/login_screen.dart';

import '../services/challenge_controller.dart';
import '../ui/ch_ui.dart';
import 'laporan_view.dart';
import 'misi_view.dart';
import 'notifikasi_view.dart';
import 'profil_view.dart';

/// Modul Challenge di mobile: Misi, Laporan, Notifikasi, Profil.
class ChallengeScreen extends StatefulWidget {
  final ValueChanged<int>? onOpenTab;
  const ChallengeScreen({super.key, this.onOpenTab});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with SingleTickerProviderStateMixin {
  late final ChallengeController _c;
  late final TabController _tabs = TabController(length: 4, vsync: this);
  int _lastSyncEpoch = -1;

  @override
  void initState() {
    super.initState();
    _c = ChallengeController(context.read<CookieRequest>());
    _c.load();
    _tabs.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loggedIn = context.watch<CookieRequest>().loggedIn;
    final syncEpoch = context.watch<AuthSessionNotifier>().syncEpoch;
    // Lihat TabVisibility: halaman yang tidak terlihat menunda penarikan
    // datanya sampai tabnya dibuka, termasuk pemuatan pertama.
    if (!TabVisibility.of(context)) return;
    if (loggedIn && _c.data == null && !_c.loading) {
      _c.load();
    } else if (_lastSyncEpoch != -1 && syncEpoch != _lastSyncEpoch) {
      _c.load(silent: true);
    }
    _lastSyncEpoch = syncEpoch;
  }

  @override
  void dispose() {
    _tabs.dispose();
    _c.dispose();
    super.dispose();
  }

  void _navigate(String link) {
    if (link.startsWith('#/')) {
      const map = {'misi': 0, 'laporan': 1, 'notifikasi': 2, 'profil': 3};
      final i = map[link.substring(2)];
      if (i != null) _tabs.animateTo(i);
    } else if (link.startsWith('/')) {
      widget.onOpenTab?.call(4);
    }
  }

  Widget _floatingTopBar(ChT t, int unread) {
    final items = <({IconData icon, String label, int badge})>[
      (icon: Icons.flag_rounded, label: 'Misi', badge: 0),
      (icon: Icons.bar_chart_rounded, label: 'Laporan', badge: 0),
      (icon: Icons.notifications_rounded, label: 'Notif', badge: unread),
      (icon: Icons.person_outline_rounded, label: 'Profil', badge: 0),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Raise(
        radius: 24,
        depth: 5,
        padding: const EdgeInsets.all(6),
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final active = _tabs.index == i;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _tabs.animateTo(i);
                  setState(() {});
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    color: active ? (t.isDark ? ChC.teal700.withValues(alpha: 0.35) : ChC.teal50) : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: t.shD.withValues(alpha: 0.6),
                              offset: const Offset(2, 2),
                              blurRadius: 5,
                            ),
                            BoxShadow(
                              color: t.shL,
                              offset: const Offset(-2, -2),
                              blurRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            item.icon,
                            size: 19,
                            color: active ? t.tealText : t.text2,
                          ),
                          if (item.badge > 0)
                            Positioned(
                              right: -8,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: ChC.danger,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${item.badge}',
                                  style: nunito(9, Colors.white, w: FontWeight.w800),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: nunito(
                          11,
                          active ? t.tealText : t.text2,
                          w: active ? FontWeight.w800 : FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('Misi & Laporan', style: fredoka(24, t.text)),
        actions: [
          IconButton(
            tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
            icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
            onPressed: () => ChScope.ctrl(context).toggle(),
          ),
        ],
      ),
      body: Column(
        children: [
          ListenableBuilder(
            listenable: _c,
            builder: (_, _) => _floatingTopBar(t, _c.data?.unread ?? 0),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _c,
              builder: (context, _) {
                if (_c.loading && _c.data == null) {
                  return Center(child: CircularProgressIndicator(color: ChC.teal500));
                }
                if (_c.data == null) return _errorView(context, t);
                return TabBarView(
                  controller: _tabs,
                  children: [
                    _wrapList(MisiView(c: _c, onOpenTab: widget.onOpenTab)),
                    _wrapList(LaporanView(c: _c, onOpenTab: widget.onOpenTab)),
                    _wrapList(NotifikasiView(c: _c, onNavigate: _navigate, onOpenTab: widget.onOpenTab)),
                    _wrapList(ProfilView(c: _c)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _wrapList(Widget child) {
    return RefreshIndicator(
      color: ChC.teal500,
      onRefresh: () => _c.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
        children: [child],
      ),
    );
  }

  Widget _errorView(BuildContext context, ChT t) {
    final loggedIn = context.read<CookieRequest>().loggedIn;
    // A backend response can mention login when its session cookie was rejected,
    // even though the local CookieRequest still says the user is logged in.
    // Do not label that state as "belum masuk"; show the backend error and let
    // the user retry or explicitly open the login screen.
    final needsLogin = !loggedIn;
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 40),
      EmptyCard(
        pose: 'bingung',
        title: needsLogin ? 'Kamu Belum Masuk Akun' : 'Belum bisa memuat data',
        text: needsLogin
            ? 'Silakan masuk akun terlebih dahulu untuk membuka Misi, Laporan & Notifikasi.'
            : (_c.error ?? 'Periksa koneksi internet dan coba lagi.'),
        actions: [
          if (needsLogin)
            ChunkyButton(
              label: 'Masuk Akun',
              kind: ChBtnKind.cta,
              onPressed: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
                if (ok == true && mounted) _c.load();
              },
            ),
          if (loggedIn && (_c.error ?? '').toLowerCase().contains('login'))
            ChunkyButton(
              label: 'Masuk ulang',
              kind: ChBtnKind.ghost,
              onPressed: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
                if (ok == true && mounted) _c.load();
              },
            ),
          ChunkyButton(label: 'Coba lagi', kind: ChBtnKind.ok, onPressed: _c.load),
        ],
      ),
    ]);
  }
}
