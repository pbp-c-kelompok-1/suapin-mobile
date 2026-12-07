import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'models/story_reward_models.dart';
import 'services/story_service.dart';

class StoryRewardsScreen extends StatefulWidget {
  const StoryRewardsScreen({super.key});

  @override
  State<StoryRewardsScreen> createState() => _StoryRewardsScreenState();
}

class _StoryRewardsScreenState extends State<StoryRewardsScreen> {
  static const _mint = Color(0xFFE7F5EE);
  static const _teal = Color(0xFF0C7775);
  static const _green = Color(0xFF1DA653);

  late StoryService _service;
  late Future<StoryRewardCatalog> _future;

  bool _claiming = false;

  @override
  void initState() {
    super.initState();

    _service = StoryService(context.read<CookieRequest>());

    _future = _service.fetchRewards();
  }

  Future<void> _reload() async {
    final future = _service.fetchRewards();

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  Future<void> _claim(StoryReward reward, StoryRewardCatalog catalog) async {
    if (_claiming || !reward.isAvailable || reward.id == null) {
      return;
    }

    setState(() => _claiming = true);

    try {
      final message = await _service.claimReward(reward.id!, catalog.csrfToken);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

      await _reload();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));

      await _reload();
    } finally {
      if (mounted) {
        setState(() => _claiming = false);
      }
    }
  }

  Widget _stat(String label, int value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F9F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _summary(StoryRewardCatalog catalog) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SETIAP LANGKAH BERARTI',
              style: TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Perjalananmu, pencapaianmu.',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Hadiah yang terbuka tetap tersimpan, '
              'meskipun streak-mu terputus.',
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _stat('Level', catalog.level)),
                const SizedBox(width: 10),
                Expanded(child: _stat('Siap diklaim', catalog.availableCount)),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(child: _stat('Sudah diklaim', catalog.claimedCount)),
                const SizedBox(width: 10),
                Expanded(child: _stat('Total XP', catalog.totalXp)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rewardCard(StoryReward reward, StoryRewardCatalog catalog) {
    final isStreak = reward.kind == 'streak';

    final status = reward.isClaimed
        ? 'Sudah diklaim'
        : reward.isAvailable
        ? 'Siap diklaim'
        : 'Belum terbuka';

    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  isStreak ? '🔥' : '🌱',
                  style: const TextStyle(fontSize: 30),
                ),
                const Spacer(),
                Chip(
                  label: Text(status),
                  backgroundColor: reward.isAvailable ? _mint : Colors.white,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              isStreak
                  ? 'STREAK ${reward.target} HARI'
                  : 'LEVEL ${reward.target}',
              style: const TextStyle(
                color: _teal,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              reward.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              isStreak
                  ? 'Raih rekor streak '
                        '${reward.target} hari untuk '
                        'membuka hadiah ini.'
                  : 'Capai Level ${reward.target} '
                        'untuk membuka hadiah ini.',
            ),

            const SizedBox(height: 14),

            Text(
              '+${reward.xp} XP',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: _teal,
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: reward.progress,
              color: _teal,
              backgroundColor: _mint,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 10),

            Text(
              '${reward.label}: '
              '${reward.current} / ${reward.target}',
            ),

            const SizedBox(height: 14),

            if (reward.isAvailable)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _green),
                  onPressed: _claiming ? null : () => _claim(reward, catalog),
                  icon: const Icon(Icons.card_giftcard),
                  label: Text(
                    _claiming ? 'Memproses...' : 'Klaim +${reward.xp} XP',
                  ),
                ),
              )
            else if (reward.isClaimed)
              const Row(
                children: [
                  Icon(Icons.check_circle, color: _green),
                  SizedBox(width: 8),
                  Text('Hadiah sudah diklaim'),
                ],
              )
            else
              const Text(
                'Teruskan progresmu untuk membuka hadiah.',
                style: TextStyle(fontSize: 12, color: Color(0xFF52645C)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mint,
      appBar: AppBar(
        backgroundColor: _mint,
        title: const Text('Milestone Rewards'),
        actions: [
          IconButton(
            onPressed: _claiming ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<StoryRewardCatalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.card_giftcard_outlined,
                      size: 48,
                      color: _teal,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Reward gagal dimuat',
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error is StoryApiException
                          ? snapshot.error.toString()
                          : 'Respons reward belum sesuai.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final catalog = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const Text(
                  'Langkah kecilmu layak dirayakan. '
                  'Buka hadiah lewat level dan '
                  'kebiasaan yang terus tumbuh.',
                ),

                const SizedBox(height: 16),

                _summary(catalog),

                const SizedBox(height: 20),

                const Text(
                  'Koleksi milestone',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                Text(
                  '${catalog.earnedCount} dari '
                  '${catalog.milestones.length} '
                  'milestone tercapai',
                ),

                const SizedBox(height: 16),

                for (final reward in catalog.milestones)
                  _rewardCard(reward, catalog),
              ],
            ),
          );
        },
      ),
    );
  }
}
