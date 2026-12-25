import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/challenge/models/challenge_models.dart';

void main() {
  group('ChallengeData chest status', () {
    test('reads claim availability and the weekly limit message', () {
      final data = ChallengeData.fromJson({
        'chest': {
          'ready': true,
          'claimed': false,
          'canClaim': false,
          'message': 'Kamu bisa klaim peti hadiah lagi minggu depan.',
        },
      });

      expect(data.chestReady, isTrue);
      expect(data.chestClaimed, isFalse);
      expect(data.chestCanClaim, isFalse);
      expect(
        data.chestMessage,
        'Kamu bisa klaim peti hadiah lagi minggu depan.',
      );
    });
  });
}
