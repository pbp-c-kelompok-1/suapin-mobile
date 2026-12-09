import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/challenge/services/challenge_action_url.dart';

void main() {
  test('accept action uses the mobile API instead of the CSRF protected web view', () {
    expect(
      mobileChallengeActionPath(
        'https://example.test/story/challenges/9b1f/accept/',
        'accept',
      ),
      '/story/api/challenges/9b1f/accept/',
    );
  });

  test('decline action uses the CSRF exempt mobile endpoint', () {
    expect(
      mobileChallengeActionPath(
        'https://example.test/challenge/duels/9b1f/decline/',
        'decline',
      ),
      '/challenge/m/duels/9b1f/decline/',
    );
  });
}
