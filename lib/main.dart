import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/authentication/screens/landing_screen.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'core/widgets/tab_visibility.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/screens/dashboard.dart';
import 'modules/authentication/profile_screen.dart';
import 'modules/scanner/scanner_screen.dart';
import 'modules/social/social_screen.dart';
import 'modules/social/widgets/social_theme.dart';
import 'modules/story/story_screen.dart';
import 'modules/challenge/screens/mission_page.dart';

void main() {
  runApp(const SuapinApp());
}

class SuapinApp extends StatefulWidget {
  const SuapinApp({super.key});

  @override
  State<SuapinApp> createState() => _SuapinAppState();
}

class _SuapinAppState extends State<SuapinApp> {
  final ChThemeController _themeController = ChThemeController();

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CookieRequest>(create: (_) => CookieRequest()),
        ChangeNotifierProvider<AuthSessionNotifier>(
          create: (_) => AuthSessionNotifier(),
        ),
      ],
      child: ChScope(
        controller: _themeController,
        child: AnimatedBuilder(
          animation: _themeController,
          builder: (context, _) {
            final t = _themeController.value ? ChT.night : ChT.light;
            SocialColors.isDark = t.isDark;
            return MaterialApp(
              title: 'Suap.in',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                brightness: t.isDark ? Brightness.dark : Brightness.light,
                scaffoldBackgroundColor: t.bg,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: ChC.teal500,
                  surface: t.surface,
                  brightness: t.isDark ? Brightness.dark : Brightness.light,
                ),
                snackBarTheme: SnackBarThemeData(
                  backgroundColor: t.isDark
                      ? const Color(0xFF244038)
                      : const Color(0xFF1F3931),
                  contentTextStyle: nunito(
                    14,
                    Colors.white,
                    w: FontWeight.w700,
                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  bool _sessionReady = false;
  bool _lastLoggedIn = false;
  bool _isResumed = true;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initSession();
    _syncTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_sessionReady || !_isResumed) return;
      final loggedIn = context.read<CookieRequest>().loggedIn;
      if (loggedIn) {
        context.read<AuthSessionNotifier>().notifyDataSync();
      }
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    if (_isResumed && mounted && _sessionReady) {
      context.read<AuthSessionNotifier>().notifyDataSync();
    }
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
    final notifier = context.read<AuthSessionNotifier>();
    if (loggedIn != _lastLoggedIn) {
      _lastLoggedIn = loggedIn;
      notifier.notifyAuthChanged();
    } else {
      notifier.notifyDataSync();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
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

    // Yang belum masuk melihat landing page, bukan cangkang bernavigasi.
    // Lima tab yang semuanya berujung "kamu belum masuk akun" bukan
    // navigasi, itu lima jalan buntu; dan bilah bawah di situ membuat
    // judul "Suap.in" tergambar dua kali.
    if (!request.loggedIn) return const LandingScreen();

    final List<Widget> rawPages = <Widget>[
      DashboardPage(onOpenTab: _openTab),
      const ScannerScreen(),
      const SocialScreen(),
      MissionPage(onOpenTab: _openTab),
      const StoryScreen(),
      const ProfileScreen(),
    ];

    // IndexedStack menahan keenam halaman tetap ter-mount. Penanda ini yang
    // membuat hanya halaman yang sedang dilihat ikut menyegarkan datanya.
    final List<Widget> pages = <Widget>[
      for (var i = 0; i < rawPages.length; i++)
        TabVisibility(isActive: i == _selectedIndex, child: rawPages[i]),
    ];

    return Scaffold(
      backgroundColor: t.bg,
      body: IndexedStack(
        key: ValueKey('tabs_${authEpoch}_${request.loggedIn}'),
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: _FloatingNeuNavBar(
        t: t,
        selectedIndex: _selectedIndex,
        onSelectTab: _openTab,
      ),
    );
  }
}

class _FloatingNeuNavBar extends StatelessWidget {
  final ChT t;
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  const _FloatingNeuNavBar({
    required this.t,
    required this.selectedIndex,
    required this.onSelectTab,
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
                  const SizedBox(width: 78),
                  Expanded(
                    child: _navItem(
                      index: 3,
                      icon: Icons.emoji_events_rounded,
                      label: 'Misi',
                    ),
                  ),
                  Expanded(
                    child: _navItem(
                      index: 4,
                      icon: Icons.auto_stories_rounded,
                      label: 'Cerita',
                    ),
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
                        scanSelected ? t.greenText : t.text2,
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
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? (t.isDark ? t.surface2 : ChC.teal50)
                : Colors.transparent,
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
                color: active ? t.tealText : t.text2,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: nunito(
                  10,
                  active ? t.tealText : t.text2,
                  w: active ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
