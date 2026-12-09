import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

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
    final t = ChScope.of(context);
    return FutureBuilder<StoryProgress>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Raise(
            radius: 24,
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(color: ChC.teal500)),
          );
        }

        final progress = snapshot.data;

        if (snapshot.hasError || progress == null) {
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
                    t.tealText,
                    w: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.3),
                ),
                const SizedBox(height: 10),
                Text(
                  'Progress XP belum dapat dimuat.',
                  style: nunito(13.5, t.text2),
                ),
                const SizedBox(height: 12),
                ChunkyButton(
                  label: 'Coba lagi',
                  kind: ChBtnKind.ghost,
                  small: true,
                  onPressed: () {
                    setState(() {
                      _future = _fetchProgress();
                    });
                  },
                ),
              ],
            ),
          );
        }

        return StoryProgressCard(progress: progress);
      },
    );
  }
}
