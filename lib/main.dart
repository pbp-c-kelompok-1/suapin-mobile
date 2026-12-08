import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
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
    // Satu CookieRequest dibagikan ke seluruh aplikasi lewat Provider, supaya cookie login
    // (sessionid Django) dipakai bersama oleh semua modul saat memanggil web service.
    return Provider(
      create: (_) => CookieRequest(),
      child: MaterialApp(
        title: 'Suap.in',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF16A34A),
            brightness: Brightness.light,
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

  /// Pindah tab bottom navigation atau drawer.
  void _openTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Seluruh 6 modul terintegrasi penuh ke dalam aplikasi
    final List<Widget> pages = [
      DashboardPage(onOpenTab: _openTab),
      const ScannerScreen(),
      const SocialScreen(),
      MissionPage(onOpenTab: _openTab),
      const StoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF16A34A), Color(0xFF15803D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.eco,
                          color: Color(0xFF16A34A),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [
                        Text(
                          'Suap.in',
                          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Piring Cerdas, Bumi Lestari',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        SizedBox(height: 6),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Color(0xFF16A34A)),
              title: const Text('Beranda & Ringkasan'),
              selected: _selectedIndex == 0,
              onTap: () {
                Navigator.pop(context);
                _openTab(0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: Color(0xFF16A34A)),
              title: const Text('FoodScan AI & Karbon'),
              selected: _selectedIndex == 1,
              onTap: () {
                Navigator.pop(context);
                _openTab(1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard, color: Colors.blue),
              title: const Text('Peringkat, Teman & Community'),
              selected: _selectedIndex == 2,
              onTap: () {
                Navigator.pop(context);
                _openTab(2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events, color: Colors.purple),
              title: const Text('Tantangan & Misi'),
              selected: _selectedIndex == 3,
              onTap: () {
                Navigator.pop(context);
                _openTab(3);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories, color: Colors.teal),
              title: const Text('Komik & Story Progression'),
              selected: _selectedIndex == 4,
              onTap: () {
                Navigator.pop(context);
                _openTab(4);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.grey),
              title: const Text('Profil Pengguna'),
              selected: _selectedIndex == 5,
              onTap: () {
                Navigator.pop(context);
                _openTab(5);
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _openTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Peringkat',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Misi',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Cerita',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
