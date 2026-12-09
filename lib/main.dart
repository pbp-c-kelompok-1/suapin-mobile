import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/screens/dashboard.dart';
import 'modules/authentication/profile_screen.dart';
import 'modules/scanner/scanner_screen.dart';
import 'modules/social/social_screen.dart';
import 'modules/story/story_screen.dart';
import 'modules/challenge/screens/mission_page.dart';

void main() {
  runApp(const SuapinApp());
}

class SuapinApp extends StatelessWidget {
  const SuapinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ChT.light;
    return MultiProvider(
      providers: [
        Provider<CookieRequest>(create: (_) => CookieRequest()),
        ChangeNotifierProvider<AuthSessionNotifier>(
          create: (_) => AuthSessionNotifier(),
        ),
      ],
      child: MaterialApp(
        title: 'Suap.in',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: t.bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: ChC.teal500,
            surface: t.surface,
            brightness: Brightness.light,
          ),
          textTheme: TextTheme(
            headlineLarge: fredoka(28, t.text, w: FontWeight.w700),
            headlineMedium: fredoka(24, t.text, w: FontWeight.w700),
            headlineSmall: fredoka(20, t.text, w: FontWeight.w600),
            titleLarge: fredoka(18, t.text, w: FontWeight.w600),
            titleMedium: nunito(15, t.text, w: FontWeight.w800),
            bodyLarge: nunito(15, t.text, w: FontWeight.w600),
            bodyMedium: nunito(13.5, t.text2, w: FontWeight.w600),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: t.bg,
            foregroundColor: t.text,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            titleTextStyle: fredoka(22, t.text, w: FontWeight.w700),
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _sessionReady = false;
  bool _lastLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  Future<void> _initSession() async {
    final request = context.read<CookieRequest>();
    await request.init();
    if (!mounted) return;
    setState(() {
      _lastLoggedIn = request.loggedIn;
      _sessionReady = true;
    });
  }

  void _openTab(int index) {
    final loggedIn = context.read<CookieRequest>().loggedIn;
    if (loggedIn != _lastLoggedIn) {
      _lastLoggedIn = loggedIn;
      context.read<AuthSessionNotifier>().notifyAuthChanged();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ChT.light;
    if (!_sessionReady) {
      return Scaffold(
        backgroundColor: t.bg,
        body: const Center(
          child: CircularProgressIndicator(color: ChC.teal500),
        ),
      );
    }

    final authEpoch = context.watch<AuthSessionNotifier>().epoch;
    final request = context.watch<CookieRequest>();
    if (request.loggedIn != _lastLoggedIn) {
      _lastLoggedIn = request.loggedIn;
    }

    final List<Widget> pages = [
      DashboardPage(onOpenTab: _openTab),
      const ScannerScreen(),
      const SocialScreen(),
      MissionPage(onOpenTab: _openTab),
      const StoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: t.bg,
      drawer: Drawer(
        backgroundColor: t.bg,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 22),
              decoration: BoxDecoration(
                color: t.surface,
                boxShadow: [
                  BoxShadow(color: t.shD, offset: const Offset(0, 4), blurRadius: 12),
                ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 54,
                    height: 54,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.eco_rounded,
                      color: ChC.green500,
                      size: 38,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Suap.in', style: fredoka(24, t.text)),
                        Text(
                          'Foto makananmu, jaga bumiku.',
                          style: nunito(12.5, t.text2, w: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _drawerTile(t, 0, Icons.home_rounded, 'Beranda & Ringkasan', ChC.green500),
            _drawerTile(t, 1, Icons.qr_code_scanner_rounded, 'FoodScan AI & Karbon', ChC.teal500),
            _drawerTile(t, 2, Icons.leaderboard_rounded, 'Peringkat & Community', ChC.blue500),
            _drawerTile(t, 3, Icons.emoji_events_rounded, 'Misi & Laporan', const Color(0xFF8B5CF6)),
            _drawerTile(t, 4, Icons.auto_stories_rounded, 'Komik & Story Progression', ChC.teal600),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Divider(),
            ),
            _drawerTile(t, 5, Icons.person_rounded, 'Profil Pengguna', t.text2),
          ],
        ),
      ),
      body: IndexedStack(
        key: ValueKey('tabs_${authEpoch}_${request.loggedIn}'),
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: _FloatingNeuNavBar(
        t: t,
        selectedIndex: _selectedIndex,
        onSelectTab: _openTab,
        onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
      ),
    );
  }

  Widget _drawerTile(ChT t, int index, IconData icon, String title, Color color) {
    final selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          _openTab(index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? ChC.teal50 : t.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(color: t.shD, offset: const Offset(2, 2), blurRadius: 6),
                    BoxShadow(color: t.shL, offset: const Offset(-2, -2), blurRadius: 6),
                  ]
                : [
                    BoxShadow(color: t.shD, offset: const Offset(4, 4), blurRadius: 10),
                    BoxShadow(color: t.shL, offset: const Offset(-4, -4), blurRadius: 10),
                  ],
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? ChC.teal700 : color),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: nunito(
                    14,
                    selected ? ChC.teal800 : t.text,
                    w: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingNeuNavBar extends StatelessWidget {
  final ChT t;
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenMenu;

  const _FloatingNeuNavBar({
    required this.t,
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final scanSelected = selectedIndex == 1;

    return Container(
      color: t.bg,
      padding: EdgeInsets.fromLTRB(14, 0, 14, 12 + bottomInset),
      child: SizedBox(
        height: 92,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Floating Neumorphic Card Bar
            Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: t.shD,
                    offset: const Offset(6, 6),
                    blurRadius: 16,
                  ),
                  BoxShadow(
                    color: t.shL,
                    offset: const Offset(-6, -6),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _navItem(
                      index: 0,
                      icon: Icons.home_rounded,
                      label: 'Home',
                    ),
                  ),
                  Expanded(
                    child: _navItem(
                      index: 2,
                      icon: Icons.leaderboard_rounded,
                      label: 'Sosial',
                    ),
                  ),
                  Expanded(
                    child: _navItem(
                      index: 3,
                      icon: Icons.emoji_events_rounded,
                      label: 'Misi',
                    ),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: _navItem(
                      index: 4,
                      icon: Icons.auto_stories_rounded,
                      label: 'Cerita',
                    ),
                  ),
                  Expanded(
                    child: _navItem(
                      index: 5,
                      icon: Icons.person_rounded,
                      label: 'Profil',
                    ),
                  ),
                  Expanded(
                    child: _menuItem(),
                  ),
                ],
              ),
            ),

            // Center Highlighted Protruding Scan Button (100% inside Stack hit-test bounds)
            Positioned(
              top: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelectTab(1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: scanSelected
                              ? [ChC.green500, ChC.teal600]
                              : [ChC.green400, ChC.teal500],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: t.surface, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: ChC.green700.withValues(alpha: 0.45),
                            offset: const Offset(0, 5),
                            blurRadius: 12,
                          ),
                          BoxShadow(
                            color: t.shL,
                            offset: const Offset(-3, -3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Scan',
                      style: nunito(
                        10.5,
                        scanSelected ? ChC.green700 : t.text2,
                        w: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final active = selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelectTab(index),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: active ? ChC.teal50 : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: t.shD.withValues(alpha: 0.65),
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
              Icon(
                icon,
                size: 21,
                color: active ? ChC.teal700 : t.text2,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: nunito(
                  10,
                  active ? ChC.teal800 : t.text2,
                  w: active ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuItem() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpenMenu,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_rounded, size: 21, color: t.text2),
              const SizedBox(height: 2),
              Text(
                'Menu',
                maxLines: 1,
                style: nunito(10, t.text2, w: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
