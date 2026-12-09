import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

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
  final _theme = ChThemeController();

  @override
  void initState() {
    super.initState();
    _c = ChallengeController(context.read<CookieRequest>());
    _c.load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _c.dispose();
    _theme.dispose();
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

  @override
  Widget build(BuildContext context) {
    return ChScope(
      controller: _theme,
      child: Builder(builder: (context) {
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
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: ListenableBuilder(
                listenable: _c,
                builder: (_, _) {
                  final unread = _c.data?.unread ?? 0;
                  return TabBar(
                    controller: _tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: t.tealText,
                    unselectedLabelColor: t.text2,
                    indicatorColor: ChC.teal500,
                    labelStyle: nunito(13.5, t.tealText, w: FontWeight.w800),
                    unselectedLabelStyle: nunito(13.5, t.text2, w: FontWeight.w700),
                    tabs: [
                      const Tab(text: 'Misi'),
                      const Tab(text: 'Laporan'),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Notifikasi'),
                            if (unread > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: ChC.danger,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '$unread',
                                  style: nunito(10.5, Colors.white, w: FontWeight.w800),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Tab(text: 'Target & Bio'),
                    ],
                  );
                },
              ),
            ),
          ),
          body: ListenableBuilder(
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
        );
      }),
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
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 40),
      EmptyCard(
        pose: 'bingung',
        title: 'Belum bisa memuat data',
        text: _c.error ?? 'Periksa koneksi dan pastikan kamu sudah masuk (login).',
        actions: [ChunkyButton(label: 'Coba lagi', kind: ChBtnKind.ok, onPressed: _c.load)],
      ),
    ]);
  }
}
