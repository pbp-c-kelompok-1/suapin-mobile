import 'story_models.dart';

class StoryOpponent {
  final int id;
  final String username;

  const StoryOpponent({required this.id, required this.username});

  factory StoryOpponent.fromJson(Map<String, dynamic> json) {
    return StoryOpponent(
      id: json['id'] as int,
      username: json['username'] as String,
    );
  }
}

class StoryChallengeCatalog {
  final String username;
  final String csrfToken;
  final List<StoryOpponent> opponents;
  final List<StoryDuel> challenges;

  const StoryChallengeCatalog({
    required this.username,
    required this.csrfToken,
    required this.opponents,
    required this.challenges,
  });

  factory StoryChallengeCatalog.fromJson(Map<String, dynamic> json) {
    return StoryChallengeCatalog(
      username: json['username'] as String,
      csrfToken: json['csrf_token'] as String,
      opponents: (json['opponents'] as List)
          .map(
            (item) =>
                StoryOpponent.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      challenges: (json['challenges'] as List)
          .map(
            (item) =>
                StoryDuel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }

  int get pendingCount =>
      challenges.where((item) => item.status == 'pending').length;

  int get activeCount =>
      challenges.where((item) => item.status == 'active').length;

  int get finishedCount =>
      challenges.where((item) => item.status == 'finished').length;
}
