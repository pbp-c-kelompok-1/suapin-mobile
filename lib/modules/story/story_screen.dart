import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'models/story_models.dart';
import 'services/story_service.dart';
import 'story_challenges_screen.dart';
import 'story_detail_screen.dart';
import 'widgets/story_async_view.dart';
import 'story_rewards_screen.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  String _query = '';
  String _filter = 'all';

  static const Color _background = Color(0xFFE7F5EE);
  static const Color _teal = Color(0xFF0C7775);
  static const Color _green = Color(0xFF1DA653);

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

  void _openRewards() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const StoryRewardsScreen()));
  }

  void _openChallenges() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StoryChallengesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        title: const Text(
          'Story',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Tantangan 1v1',
            icon: const Icon(Icons.people_outline),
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
                const Text(
                  'Ikuti Alya dan Tunas menelusuri cerita '
                  'di balik setiap suapan.',
                  style: TextStyle(fontSize: 14, color: Color(0xFF52645C)),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _teal),
                      onPressed: () {},
                      child: const Text('Story'),
                    ),
                    OutlinedButton(
                      onPressed: _openRewards,
                      child: const Text('Milestone Rewards'),
                    ),
                    OutlinedButton(
                      onPressed: _openChallenges,
                      child: const Text('Tantangan 1v1'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StoryAsyncView<StoryCatalog>(
              key: ObjectKey(request),
              load: StoryService(request).fetchComics,
              children: (context, catalog) {
                final comics = _filterComics(catalog.comics);

                return [
                  _buildLevelCard(catalog.userLevel),
                  const SizedBox(height: 20),

                  TextField(
                    onChanged: (value) {
                      setState(() => _query = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau topik cerita...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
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
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('Semua bab')),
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
                    style: const TextStyle(color: Color(0xFF52645C)),
                  ),

                  const SizedBox(height: 12),

                  if (comics.isEmpty)
                    const StoryMessage(
                      icon: Icons.auto_stories_outlined,
                      title: 'Cerita tidak ditemukan',
                      message: 'Coba kata kunci atau filter lainnya.',
                    ),

                  for (final comic in comics) _buildComicCard(comic),
                ];
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(int level) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PERJALANANMU',
              style: TextStyle(
                color: _teal,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.3,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Level $level',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Buka cerita baru seiring kenaikan levelmu.'),
          ],
        ),
      ),
    );
  }

  Widget _buildComicCard(StoryComic comic) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: comic.isUnlocked
                    ? const Color(0xFFD4EDE3)
                    : const Color(0xFFE8EBE7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                comic.isUnlocked
                    ? Icons.auto_stories_rounded
                    : Icons.lock_outline,
                size: 48,
                color: _teal,
              ),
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
              style: const TextStyle(fontSize: 12, color: Color(0xFF52645C)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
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
                child: Text(
                  comic.isUnlocked
                      ? 'Baca cerita →'
                      : 'Terbuka di Level ${comic.unlockLevel}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
