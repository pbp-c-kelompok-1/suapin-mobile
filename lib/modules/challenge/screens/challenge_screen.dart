import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../services/challenge_controller.dart';
import '../ui/ch_ui.dart';
import 'laporan_view.dart';
import 'misi_view.dart';
import 'notifikasi_view.dart';
import 'profil_view.dart';

/// Modul Challenge di mobile: Misi, Laporan, Notifikasi, Profil
/// (sama dengan 4 halaman pada web: challenge/#/misi, #/laporan, #/notifikasi, #/profil).
class ChallengeScreen extends StatefulWidget {
  /// Pindah tab bottom navigation utama (1 = Scan, 2 = Peringkat, 4 = Cerita).
  final ValueChanged<int>? onOpenTab;
  const ChallengeScreen({super.key, this.onOpenTab});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  late final ChallengeController _c;
  final _theme = ChThemeController();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _c = ChallengeController(context.read<CookieRequest>());
    _c.load();
  }

  @override
  void dispose() {
    _c.dispose();
    _theme.dispose();
    super.dispose();
  }

  /// Link notifikasi dari server: "#/misi" (halaman ini) atau "/story/..." (halaman lain).
  void _navigate(String link) {
    if (link.startsWith('#/')) {
      const map = {'misi': 0, 'laporan': 1, 'notifikasi': 2, 'profil': 3};
      final i = map[link.substring(2)];
      if (i != null) setState(() => _tab = i);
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
          body: SafeArea(
            child: Column(children: [
              ListenableBuilder(
                listenable: _c,
                builder: (_, _) => _NavBar(
                  index: _tab,
                  unread: _c.data?.unread ?? 0,
                  onTab: (i) => setState(() => _tab = i),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _c,
                  builder: (context, _) {
                    if (_c.loading && _c.data == null) {
                      return Center(child: CircularProgressIndicator(color: ChC.teal500));
                    }
                    if (_c.data == null) return _errorView(context, t);
                    return RefreshIndicator(
                      color: ChC.teal500,
                      onRefresh: () => _c.load(silent: true),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(anim),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(key: ValueKey(_tab), child: _page()),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        );
      }),
    );
  }

  Widget _page() {
    switch (_tab) {
      case 1:
        return LaporanView(c: _c, onOpenTab: widget.onOpenTab);
      case 2:
        return NotifikasiView(c: _c, onNavigate: _navigate, onOpenTab: widget.onOpenTab);
      case 3:
        return ProfilView(c: _c);
      default:
        return MisiView(c: _c, onOpenTab: widget.onOpenTab);
    }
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

/// Bar navigasi 4 halaman + tombol tema (padanan sidebar/bottom-nav web).
class _NavBar extends StatelessWidget {
  final int index, unread;
  final ValueChanged<int> onTab;
  const _NavBar({required this.index, required this.unread, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    const items = [
      ('target', 'Misi'),
      ('chart', 'Laporan'),
      ('bell', 'Notifikasi'),
      ('user', 'Profil'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Raise(
        radius: 24,
        depth: 5,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTab(i),
                child: _item(t, items[i].$1, items[i].$2, selected: i == index, badge: i == 2 ? unread : 0),
              ),
            ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => ChScope.ctrl(context).toggle(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: t.shD, offset: const Offset(4, 4), blurRadius: 9),
                  BoxShadow(color: t.shL, offset: const Offset(-4, -4), blurRadius: 9),
                ],
              ),
              child: Center(child: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _item(ChT t, String icon, String label, {required bool selected, required int badge}) {
    final col = selected ? t.tealText : t.text2;
    final inner = Column(mainAxisSize: MainAxisSize.min, children: [
      ChIcon(icon, size: 20, color: col),
      const SizedBox(height: 2),
      Text(label, maxLines: 1, style: nunito(10.4, col, w: FontWeight.w800)),
    ]);
    return Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
      selected
          ? InsetBox(radius: 16, depth: 3, blur: 7, padding: const EdgeInsets.symmetric(vertical: 8), child: Center(child: inner))
          : Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: inner),
      if (badge > 0)
        Positioned(
          top: 0,
          right: 2,
          child: Container(
            constraints: const BoxConstraints(minWidth: 18),
            height: 18,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ChC.danger,
              borderRadius: BorderRadius.circular(99),
              boxShadow: const [BoxShadow(color: Color(0xFFB32F2F), offset: Offset(0, 2))],
            ),
            child: Text('$badge', style: nunito(10.5, Colors.white, w: FontWeight.w800)),
          ),
        ),
    ]);
  }
}
