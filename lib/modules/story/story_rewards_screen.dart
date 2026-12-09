import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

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

      chConfetti(context, n: 70);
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F9F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF52645C),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF142C25),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFDCEAE3)),
      boxShadow: [
        BoxShadow(
          color: _teal.withValues(alpha: 0.12),
          blurRadius: 18,
          offset: const Offset(5, 8),
        ),
        const BoxShadow(
          color: Colors.white,
          blurRadius: 12,
          offset: Offset(-4, -4),
        ),
      ],
    );
  }

  Widget _summary(StoryRewardCatalog catalog) {
    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SETIAP LANGKAH BERARTI',
            style: TextStyle(
              color: _teal,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Perjalananmu, pencapaianmu.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF142C25),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Hadiah yang terbuka tetap tersimpan, '
            'meskipun streak-mu terputus.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF52645C),
            ),
          ),

          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              final stats = [
                _stat('Level', catalog.level),
                _stat('Siap diklaim', catalog.availableCount),
                _stat('Sudah diklaim', catalog.claimedCount),
                _stat('Total XP', catalog.totalXp),
              ];

              final columns = constraints.maxWidth >= 700 ? 4 : 2;

              const gap = 12.0;

              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * gap) / columns;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final stat in stats)
                    SizedBox(width: itemWidth, child: stat),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(StoryReward reward) {
    final status = reward.isClaimed
        ? 'Sudah diklaim'
        : reward.isAvailable
        ? 'Siap diklaim'
        : 'Belum terbuka';

    final color = reward.isClaimed
        ? _green
        : reward.isAvailable
        ? _teal
        : const Color(0xFF52645C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: reward.isClaimed || reward.isAvailable
            ? _mint
            : const Color(0xFFF7FAF8),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _teal.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _rewardCard(StoryReward reward, StoryRewardCatalog catalog) {
    final isStreak = reward.kind == 'streak';

    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isStreak
                    ? Icons.local_fire_department_rounded
                    : Icons.eco_rounded,
                size: 32,
                color: isStreak ? const Color(0xFFEA580C) : _teal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _statusBadge(reward),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            isStreak
                ? 'STREAK ${reward.target} HARI'
                : 'LEVEL ${reward.target}',
            style: const TextStyle(
              color: _teal,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            reward.title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF142C25),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            isStreak
                ? 'Raih rekor streak ${reward.target} hari '
                      'untuk membuka hadiah ini.'
                : 'Capai Level ${reward.target} '
                      'untuk membuka hadiah ini.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF52645C),
            ),
          ),

          const SizedBox(height: 20),

          const Spacer(),

          Text(
            '+${reward.xp} XP',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _teal,
            ),
          ),

          const SizedBox(height: 14),

          LinearProgressIndicator(
            value: reward.progress.clamp(0.0, 1.0).toDouble(),
            color: _teal,
            backgroundColor: _mint,
            minHeight: 8,
            borderRadius: BorderRadius.circular(20),
          ),

          const SizedBox(height: 10),

          Text(
            '${reward.label}: '
            '${reward.current} / ${reward.target}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF52645C),
            ),
          ),

          const SizedBox(height: 18),

          if (reward.isClaimed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded, color: _green, size: 18),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Hadiah sudah diklaim',
                      style: TextStyle(
                        color: _green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (reward.isAvailable)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _green,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _claiming || reward.id == null
                    ? null
                    : () => _claim(reward, catalog),
                icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                label: Text(
                  _claiming ? 'Memproses...' : 'Klaim +${reward.xp} XP',
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Teruskan progresmu untuk membuka hadiah.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFF52645C),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rewardGrid(StoryRewardCatalog catalog) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 900
            ? 3
            : width >= 600
            ? 2
            : 1;

        const gap = 18.0;

        final rewards = catalog.milestones;

        return Column(
          children: [
            for (int start = 0; start < rewards.length; start += columns) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: gap),

                      Expanded(
                        child: start + column < rewards.length
                            ? _rewardCard(rewards[start + column], catalog)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: gap),
            ],
          ],
        );
      },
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
            tooltip: 'Muat ulang reward',
          ),
        ],
      ),

      body: FutureBuilder<StoryRewardCatalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: _teal));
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
            color: _teal,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Langkah kecilmu layak dirayakan. '
                        'Buka hadiah lewat level dan '
                        'kebiasaan yang terus tumbuh.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF52645C),
                        ),
                      ),

                      const SizedBox(height: 24),

                      _summary(catalog),

                      const SizedBox(height: 30),

                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          const Text(
                            'Koleksi milestone',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF142C25),
                            ),
                          ),

                          Text(
                            '${catalog.earnedCount} dari '
                            '${catalog.milestones.length} '
                            'milestone tercapai',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF52645C),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      _rewardGrid(catalog),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
