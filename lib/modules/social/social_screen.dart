import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

import 'screens/campus_war_tab.dart';
import 'screens/community_tab.dart';
import 'screens/friends_tab.dart';
import 'screens/leaderboard_tab.dart';
import 'services/social_service.dart';

/// Halaman utama modul Social (tab "Sosial" di floating navbar).
class SocialScreen extends StatefulWidget {
  final int initialTab;
  final SocialService? service;

  const SocialScreen({super.key, this.initialTab = 0, this.service});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs =
      TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.initialTab;
    _tabs.addListener(() {
      if (_tabs.index != _activeIndex && mounted) {
        setState(() => _activeIndex = _tabs.index);
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    _tabs.animateTo(index);
    setState(() => _activeIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    const items = [
      (Icons.leaderboard_rounded, 'Peringkat'),
      (Icons.emoji_events_rounded, 'Campus War'),
      (Icons.group_rounded, 'Teman'),
      (Icons.map_rounded, 'Community'),
    ];

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('Peringkat & Teman', style: fredoka(24, t.text)),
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
          // Floating Neumorphic Top Menu Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Raise(
              radius: 24,
              depth: 5,
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _openTab(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            color: _activeIndex == i ? ChC.teal50 : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: _activeIndex == i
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
                              Icon(
                                items[i].$1,
                                size: 20,
                                color: _activeIndex == i ? ChC.teal700 : t.text2,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                items[i].$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: nunito(
                                  10.5,
                                  _activeIndex == i ? ChC.teal800 : t.text2,
                                  w: _activeIndex == i ? FontWeight.w800 : FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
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
          ),
        ],
      ),
    );
  }
}
