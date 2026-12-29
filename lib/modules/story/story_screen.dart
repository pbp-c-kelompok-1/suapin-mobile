import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/widgets/tab_visibility.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

import 'models/story_models.dart';
import 'services/story_service.dart';
import 'story_challenges_screen.dart';
import 'story_detail_screen.dart';
import 'widgets/story_async_view.dart';
import 'story_rewards_screen.dart';
import 'widgets/story_progress_section.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  String _query = '';
  String _filter = 'all';
  int _refreshVersion = 0;
  bool _wasActive = false;

  static const Color _teal = Color(0xFF0C7775);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isActive = TabVisibility.of(context);
    if (isActive && !_wasActive) {
      // The IndexedStack keeps Story mounted while other tabs mutate XP.
      // Reload its catalog and progress when the user returns to Story.
      _refreshVersion++;
    }
    _wasActive = isActive;
  }

  List<StoryComic> _filterComics(List<StoryComic> comics) {
    final query = _query.trim().toLowerCase();

    return comics.where((comic) {
      final matchesQuery =
          comic.title.toLowerCase().contains(query) ||
          comic.description.toLowerCase().contains(query);

      final matchesStatus =
          _filter == 'all' ||
          (_filter == 'unlocked' && comic.isUnlocked) ||
          (_filter == 'locked' && !comic.isUnlocked);

      return matchesQuery && matchesStatus;
    }).toList();
  }

  Future<void> _openRewards() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const StoryRewardsScreen()));

    if (!mounted) return;

    setState(() {
      _refreshVersion++;
    });
  }

  Future<void> _openChallenges() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StoryChallengesScreen()),
    );

    if (!mounted) return;

    setState(() {
      _refreshVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final request = context.watch<CookieRequest>();

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('Story', style: fredoka(24, t.text)),
        actions: [
          IconButton(
            tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
            icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
            onPressed: () => ChScope.ctrl(context).toggle(),
          ),
          IconButton(
            tooltip: 'Tantangan 1v1',
            icon: Icon(Icons.people_outline, color: t.text2),
            onPressed: _openChallenges,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ikuti Alya dan Tunas menelusuri cerita '
                  'di balik setiap suapan.',
                  style: nunito(14, t.text2),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ChunkyButton(
                      label: 'Story',
                      kind: ChBtnKind.ok,
                      small: true,
                      onPressed: () {},
                    ),
                    ChunkyButton(
                      label: 'Milestone Rewards',
                      kind: ChBtnKind.ghost,
                      small: true,
                      onPressed: _openRewards,
                    ),
                    ChunkyButton(
                      label: 'Tantangan 1v1',
                      kind: ChBtnKind.ghost,
                      small: true,
                      onPressed: _openChallenges,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: StoryAsyncView<StoryCatalog>(
                  key: ValueKey((request, _refreshVersion)),
                  load: StoryService(request).fetchComics,
                  children: (context, catalog) {
                    final comics = _filterComics(catalog.comics);

                    return [
                      StoryProgressSection(
                        service: StoryService(request),
                        userLevel: catalog.userLevel,
                      ),
                      const SizedBox(height: 20),

                      TextField(
                        onChanged: (value) {
                          setState(() => _query = value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari judul atau topik cerita...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: t.surface2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        initialValue: _filter,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Tampilkan bab',
                          filled: true,
                          fillColor: t.surface2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text('Semua bab'),
                          ),
                          DropdownMenuItem(
                            value: 'unlocked',
                            child: Text('Bab terbuka'),
                          ),
                          DropdownMenuItem(
                            value: 'locked',
                            child: Text('Bab terkunci'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _filter = value);
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      Text(
                        '${comics.length} bab ditemukan',
                        style: nunito(14, t.text2),
                      ),

                      const SizedBox(height: 12),

                      if (comics.isEmpty)
                        const StoryMessage(
                          icon: Icons.auto_stories_outlined,
                          title: 'Cerita tidak ditemukan',
                          message: 'Coba kata kunci atau filter lainnya.',
                        ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;

                          final columns = width >= 1000
                              ? 3
                              : width >= 600
                              ? 2
                              : 1;

                          const spacing = 16.0;

                          final cardWidth =
                              (width - (spacing * (columns - 1))) / columns;

                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final comic in comics)
                                SizedBox(
                                  width: cardWidth,
                                  child: _buildComicCard(comic),
                                ),
                            ],
                          );
                        },
                      ),
                    ];
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _chapterScene(int bab) {
    switch (bab) {
      case 1:
        return 'farm';
      case 2:
        return 'kitchen';
      case 3:
        return 'journey';
      case 4:
        return 'garden';
      case 5:
        return 'market';
      case 6:
        return 'canteen';
      default:
        return 'farm';
    }
  }

  Widget _buildComicCard(StoryComic comic) {
    final t = ChScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Raise(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColorFiltered(
                    colorFilter: comic.isUnlocked
                        ? const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.srcOver,
                          )
                        : const ColorFilter.matrix([
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
                    child: AspectRatio(
                      aspectRatio: 2,
                      child: Image.asset(
                        'assets/images/story-scene-${_chapterScene(comic.bab)}.png',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: t.surface2,
                            child: const Icon(
                              Icons.auto_stories_rounded,
                              color: _teal,
                              size: 48,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      comic.bab.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: t.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BAB ${comic.bab}',
                  style: const TextStyle(
                    color: _teal,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
                Chip(
                  avatar: Icon(
                    comic.isUnlocked ? Icons.lock_open : Icons.lock_outline,
                    size: 15,
                  ),
                  label: Text(
                    comic.isUnlocked ? 'Terbuka' : 'Lv ${comic.unlockLevel}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comic.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(comic.description),
            const SizedBox(height: 16),
            Text(
              '${comic.pageCount} halaman · Cerita fiksi edukatif',
              style: nunito(12, t.text2),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ChunkyButton(
                label: comic.isUnlocked
                    ? 'Baca cerita →'
                    : 'Terbuka di Level ${comic.unlockLevel}',
                kind: comic.isUnlocked ? ChBtnKind.ok : ChBtnKind.ghost,
                small: true,
                onPressed: comic.isUnlocked
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StoryDetailScreen(
                              bab: comic.bab,
                              title: comic.title,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
