import 'package:material_ui/material_ui.dart';

import 'screens/campus_war_tab.dart';
import 'screens/community_tab.dart';
import 'screens/friends_tab.dart';
import 'screens/leaderboard_tab.dart';
import 'services/social_service.dart';
import 'widgets/social_theme.dart';

/// Halaman utama modul Social (menu "Peringkat" di bottom navigation).
///
/// Berisi 4 tab yang masing-masing mengambil data dari API Django REST Framework:
///   Peringkat  -> GET  /social/api/leaderboard/
///   Campus War -> GET  /social/api/campus-war/       (+ POST /social/api/campus/)
///   Teman      -> GET  /social/api/friends/          (+ POST kirim/terima/tolak/hapus)
///   Community  -> GET  /social/api/community/...     (+ POST nearest/share/delete)
class SocialScreen extends StatefulWidget {
  /// Tab yang dibuka pertama kali (0 = Peringkat, 1 = Campus War, 2 = Teman, 3 = Community).
  final int initialTab;

  /// Service API untuk semua tab; null = memakai CookieRequest aplikasi (diisi saat widget test).
  final SocialService? service;

  const SocialScreen({super.key, this.initialTab = 0, this.service});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this, initialIndex: widget.initialTab);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openTab(int index) => _tabs.animateTo(index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SocialColors.bg,
      appBar: AppBar(
        backgroundColor: SocialColors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text('Peringkat & Teman', style: SocialText.fredoka(24)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: SocialColors.teal700,
          unselectedLabelColor: SocialColors.text2,
          indicatorColor: SocialColors.teal500,
          labelStyle: SocialText.nunito(14, weight: FontWeight.w800),
          unselectedLabelStyle: SocialText.nunito(14),
          tabs: const [
            Tab(icon: Icon(Icons.leaderboard_outlined), text: 'Peringkat'),
            Tab(icon: Icon(Icons.emoji_events_outlined), text: 'Campus War'),
            Tab(icon: Icon(Icons.group_outlined), text: 'Teman'),
            Tab(icon: Icon(Icons.map_outlined), text: 'Community'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        // Geser kiri/kanan dimatikan supaya tidak bentrok dengan geser peta di tab Community.
        physics: const NeverScrollableScrollPhysics(),
        children: [
          LeaderboardTab(onOpenTab: _openTab, service: widget.service),
          CampusWarTab(service: widget.service),
          FriendsTab(onOpenTab: _openTab, service: widget.service),
          CommunityTab(service: widget.service),
        ],
      ),
    );
  }
}
