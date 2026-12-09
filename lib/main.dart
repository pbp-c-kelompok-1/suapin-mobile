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
  int _selectedIndex = 0;
  bool _lastLoggedIn = false;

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
                    errorBuilder: (context, error, stackTrace) => Icon(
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
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: t.surface,
          boxShadow: [
            BoxShadow(
              color: t.shD.withValues(alpha: 0.7),
              offset: const Offset(0, -4),
              blurRadius: 16,
            ),
          ],
        ),
        child: NavigationBar(
          backgroundColor: t.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: ChC.teal100,
          selectedIndex: _selectedIndex,
          onDestinationSelected: _openTab,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: t.text2),
              selectedIcon: const Icon(Icons.home_rounded, color: ChC.teal700),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded, color: t.text2),
              selectedIcon: const Icon(Icons.qr_code_scanner_rounded, color: ChC.teal700),
              label: 'Scan',
            ),
            NavigationDestination(
              icon: Icon(Icons.leaderboard_outlined, color: t.text2),
              selectedIcon: const Icon(Icons.leaderboard_rounded, color: ChC.teal700),
              label: 'Peringkat',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined, color: t.text2),
              selectedIcon: const Icon(Icons.emoji_events_rounded, color: ChC.teal700),
              label: 'Misi',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined, color: t.text2),
              selectedIcon: const Icon(Icons.auto_stories_rounded, color: ChC.teal700),
              label: 'Cerita',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: t.text2),
              selectedIcon: const Icon(Icons.person_rounded, color: ChC.teal700),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(ChT t, int index, IconData icon, String title, Color color) {
    final selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected ? ChC.teal100 : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: Icon(icon, color: selected ? ChC.teal700 : color),
          title: Text(
            title,
            style: nunito(14, selected ? ChC.teal800 : t.text,
                w: selected ? FontWeight.w800 : FontWeight.w700),
          ),
          onTap: () {
            Navigator.pop(context);
            _openTab(index);
          },
        ),
      ),
    );
  }
}
