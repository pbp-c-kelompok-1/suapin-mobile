import 'package:material_ui/material_ui.dart';

import '../models/story_models.dart';

class StoryProgressCard extends StatelessWidget {
  final StoryProgress progress;

  const StoryProgressCard({super.key, required this.progress});

  static const Color _teal = Color(0xFF0C7775);
  static const Color _mint = Color(0xFFE7F5EE);

  @override
  Widget build(BuildContext context) {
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
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    progress.tierName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF142820),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Lv ${progress.level}',
                    style: const TextStyle(
                      color: _teal,
                      fontWeight: FontWeight.bold,
                    ),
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
                backgroundColor: const Color(0xFFD9EBE3),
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
              style: const TextStyle(fontSize: 13, color: Color(0xFF52645C)),
            ),
            const SizedBox(height: 12),
            Text(
              'Total XP: ${progress.totalXp}',
              style: const TextStyle(color: _teal, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
