import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/story/models/story_models.dart';

void main() {
  group('Story Models Tests', () {
    test('StoryCatalog parses correctly from JSON', () {
      final json = {
        'user_level': 2,
        'comics': [
          {
            'id': 'c1',
            'bab': 1,
            'title': 'Awal Mula Jejak Karbon',
            'description': 'Mengenal dampak makanan',
            'unlock_level': 1,
            'total_pages': 4,
            'is_published': true,
            'page_count': 4,
            'is_unlocked': true,
          },
          {
            'id': 'c2',
            'bab': 2,
            'title': 'Misteri Daging Merah',
            'description': 'Dampak emisi daging',
            'unlock_level': 3,
            'total_pages': 5,
            'is_published': true,
            'page_count': 5,
            'is_unlocked': false,
          },
        ],
      };

      final catalog = StoryCatalog.fromJson(json);

      expect(catalog.userLevel, 2);
      expect(catalog.comics.length, 2);
      expect(catalog.comics[0].title, 'Awal Mula Jejak Karbon');
      expect(catalog.comics[0].isUnlocked, true);
      expect(catalog.comics[1].isUnlocked, false);
    });

    test('StoryDetail parses correctly from JSON', () {
      final json = {
        'user_level': 2,
        'comic': {
          'id': 'c1',
          'bab': 1,
          'title': 'Awal Mula Jejak Karbon',
          'description': 'Mengenal dampak makanan',
          'unlock_level': 1,
          'total_pages': 1,
          'is_published': true,
          'page_count': 1,
          'is_unlocked': true,
          'pages': [
            {
              'id': 1,
              'position': 1,
              'title': 'Panel Pembuka',
              'scene': 'Warung makan',
              'narration': 'Di suatu siang yang terik...',
              'speaker_one': 'Budi',
              'dialogue_one': 'Makan apa ya hari ini?',
              'speaker_two': 'Siti',
              'dialogue_two': 'Yang rendah karbon dong!',
              'takeaway': 'Pilihlah menu nabati.',
              'action': 'Pesan gado-gado.',
              'source_label': 'Kementerian LHK',
              'source_url': 'https://menlhk.go.id',
            },
          ],
        },
      };

      final detail = StoryDetail.fromJson(json);

      expect(detail.userLevel, 2);
      expect(detail.comic.title, 'Awal Mula Jejak Karbon');
      expect(detail.pages.length, 1);
      expect(detail.pages[0].position, 1);
      expect(detail.pages[0].title, 'Panel Pembuka');
    });
  });
}
