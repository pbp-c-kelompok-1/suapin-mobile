import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/gamification/dashboard.dart';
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
    return Provider<CookieRequest>(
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
      DashboardView(onOpenTab: _openTab),
      const ScannerScreen(),
      const SocialScreen(),
      const MissionPage(),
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
              title: const Text('Peringkat & Campus War'),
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
            ListTile(
              leading: const Icon(Icons.military_tech, color: Colors.amber),
              title: const Text('Gamifikasi & Level'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardPage()),
                );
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
      body: pages[_selectedIndex],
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

class DashboardView extends StatelessWidget {
  /// Callback dari MainNavigationScreen untuk berpindah tab bottom navigation.
  final ValueChanged<int> onOpenTab;

  const DashboardView({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Suap.in',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF16A34A), Color(0xFF15803D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Pejuang Hijau!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Foto makananmu hari ini dan lacak emisi karbon porsi harianmu.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              color: Colors.orangeAccent,
                              size: 18,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Streak: 3 Hari',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.eco,
                              color: Colors.lightGreenAccent,
                              size: 18,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Tunas',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
<<<<<<< HEAD
              'Modul Suap.in Mobile',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
=======
              'Modul Terintegrasi Suap.in',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
>>>>>>> 2b0c1f36d957f96131b95deefd3ce17549a2709b
            ),
            const SizedBox(height: 12),
            _buildModuleCard(
              context,
              icon: Icons.camera_alt_outlined,
              title: 'FoodScan AI & Karbon',
              subtitle: 'Lacak jejak karbon dari makanan Indonesia',
              color: const Color(0xFF16A34A),
              tabIndex: 1, // Scan
            ),
            _buildModuleCard(
              context,
              icon: Icons.military_tech_outlined,
              title: 'Gamifikasi & Level',
              subtitle: 'Kumpulkan XP, naikkan level, dan raih lencana',
              color: Colors.amber.shade800,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardPage()),
                );
              },
            ),
            _buildModuleCard(
              context,
              icon: Icons.leaderboard_outlined,
              title: 'Leaderboard & Campus War',
              subtitle: 'Peringkat teman dan kompetisi kampus',
              color: Colors.blue.shade700,
              tabIndex: 2, // Peringkat
            ),
            _buildModuleCard(
              context,
              icon: Icons.track_changes_outlined,
              title: 'Tantangan Harian & Laporan',
              subtitle: 'Selesaikan misi ramah lingkungan tiap hari',
              color: Colors.purple.shade700,
              tabIndex: 3, // Tantangan
            ),
            _buildModuleCard(
              context,
              icon: Icons.auto_stories_outlined,
              title: 'Story Progression & Duel 1v1',
              subtitle: 'Buka bab komik digital dan tantang teman',
              color: Colors.teal.shade700,
<<<<<<< HEAD
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const StoryScreen()),
                );
              },
=======
              tabIndex: 4, // Cerita
            ),
            _buildModuleCard(
              context,
              icon: Icons.person_outline,
              title: 'Profil & Akun Pengguna',
              subtitle: 'Kelola identitas, statistik, dan riwayat login',
              color: Colors.indigo.shade700,
              tabIndex: 5, // Profil
>>>>>>> 2b0c1f36d957f96131b95deefd3ce17549a2709b
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    int? tabIndex,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () {
          if (onTap != null) {
            onTap();
          } else if (tabIndex != null) {
            onOpenTab(tabIndex);
          }
        },
      ),
    );
  }
}
<<<<<<< HEAD

class ChallengePlaceholderView extends StatelessWidget {
  const ChallengePlaceholderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tantangan')),
      body: const Center(child: Text('Modul Tantangan & Laporan Mingguan')),
    );
  }
}
=======
>>>>>>> 2b0c1f36d957f96131b95deefd3ce17549a2709b
