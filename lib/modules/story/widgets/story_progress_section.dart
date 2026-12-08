import 'package:material_ui/material_ui.dart';

import '../models/story_models.dart';
import '../services/story_service.dart';
import 'story_progress_card.dart';

class StoryProgressSection extends StatefulWidget {
  final StoryService service;
  final int userLevel;

  const StoryProgressSection({
    super.key,
    required this.service,
    required this.userLevel,
  });

  @override
  State<StoryProgressSection> createState() => _StoryProgressSectionState();
}

class _StoryProgressSectionState extends State<StoryProgressSection> {
  late Future<StoryProgress> _future;

  Future<StoryProgress> _fetchProgress() async {
    final catalog = await widget.service.fetchChallengeCatalog();

    return widget.service.fetchProgress(expectedUsername: catalog.username);
  }

  @override
  void initState() {
    super.initState();
    _future = _fetchProgress();
  }

  @override
  void didUpdateWidget(covariant StoryProgressSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userLevel != widget.userLevel ||
        oldWidget.service.request != widget.service.request) {
      _future = _fetchProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<StoryProgress>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final progress = snapshot.data;

        if (snapshot.hasError ||
            progress == null ||
            progress.level != widget.userLevel) {
          return Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PERJALANANMU',
                    style: TextStyle(
                      color: Color(0xFF0C7775),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Progress XP belum dapat dimuat.'),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _future = _fetchProgress();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        return StoryProgressCard(progress: progress);
      },
    );
  }
}
