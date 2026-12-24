import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

import '../models/story_models.dart';

class StoryProgressCard extends StatelessWidget {
  final StoryProgress progress;

  const StoryProgressCard({super.key, required this.progress});

  static const Color _teal = Color(0xFF0C7775);

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Raise(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERJALANANMU',
            style: nunito(
              12,
              _teal,
              w: FontWeight.w800,
            ).copyWith(letterSpacing: 1.3),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(progress.tierName, style: fredoka(22, t.text)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: t.isDark ? ChC.teal700 : ChC.teal50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Lv ${progress.level}',
                  style: nunito(13, _teal, w: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.progress,
              minHeight: 12,
              color: _teal,
              backgroundColor: t.isDark ? t.surface2 : const Color(0xFFD9EBE3),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            progress.isMaxLevel
                ? 'Level maksimum tercapai!'
                : '${progress.xpCurrent} / '
                      '${progress.xpNeeded} XP · '
                      '${progress.remainingXp} XP lagi ke '
                      'Level ${progress.level + 1}',
            style: nunito(13, t.text2),
          ),
          const SizedBox(height: 12),
          Text(
            'Total XP: ${progress.totalXp}',
            style: nunito(13.5, _teal, w: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
