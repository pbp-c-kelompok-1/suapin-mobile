// Test pengolahan JSON modul Social (tanpa internet).
// Contoh JSON di bawah sama bentuknya dengan respons API /social/api/... di repo web.
// Jalankan: flutter test test/social_models_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/social/models/social_models.dart';

void main() {
  test('LeaderboardData membaca baris peringkat dari JSON', () {
    final data = LeaderboardData.fromJson({
      'tab': 'national',
      'tabs': [],
      'min_scans': 3,
      'my_scans': 1,
      'scans_needed': 2,
      'reason': '',
      'results': [
        {'pos': 1, 'username': 'nami', 'campus': 'UI', 'scans': 3, 'avg_co2': 300,
         'total_kg': 0.9, 'is_me': false, 'gap': false},
        {'pos': 7, 'username': 'iqbal', 'campus': null, 'scans': 4, 'avg_co2': 812,
         'total_kg': 3, 'is_me': true, 'gap': true},
      ],
    });
    expect(data.results.length, 2);
    expect(data.results.first.username, 'nami');
    expect(data.results.last.campus, isNull);
    expect(data.results.last.totalKg, 3.0); // angka bulat dari JSON tetap jadi double
    expect(data.results.last.isMe && data.results.last.gap, isTrue);
    expect(data.scansNeeded, 2);
  });

  test('CampusWarData: kampus yang belum masuk peringkat punya pos null', () {
    final data = CampusWarData.fromJson({
      'period_start': '2026-11-01',
      'min_scans': 3,
      'my_campus': {'id': 1, 'name': 'Universitas Indonesia', 'short_name': 'UI', 'city': 'Depok'},
      'results': [
        {'id': 1, 'name': 'Universitas Indonesia', 'short_name': 'UI', 'city': 'Depok', 'pos': 1,
         'avg_co2': 450, 'scans': 6, 'active_members': 2, 'member_count': 2, 'total_kg': 2.7},
        {'id': 2, 'name': 'Institut Teknologi Bandung', 'short_name': 'ITB', 'city': 'Bandung',
         'pos': null, 'avg_co2': null, 'scans': 0, 'active_members': 0, 'member_count': 0, 'total_kg': 0},
      ],
    });
    expect(data.myCampus?.shortName, 'UI');
    expect(data.results[0].pos, 1);
    expect(data.results[1].pos, isNull);
    expect(data.results[1].avgCo2, isNull);
  });

  test('FriendsData membaca teman, permintaan, dan hasil pencarian', () {
    final data = FriendsData.fromJson({
      'q': 'a',
      'friends': [
        {'user': {'id': 2, 'username': 'nami', 'campus': 'UI'}, 'xp': 120, 'friendship_id': 5},
      ],
      'incoming': [
        {'id': 9, 'user': {'id': 3, 'username': 'acan', 'campus': null}, 'status': 'pending',
         'created_at': '2026-11-18T10:00:00+07:00', 'created_ago': '2 jam lalu'},
      ],
      'outgoing': [],
      'results': [
        {'user': {'id': 3, 'username': 'acan', 'campus': null}, 'status': 'received', 'friendship_id': 9},
      ],
    });
    expect(data.friends.single.friendshipId, 5);
    expect(data.incoming.single.user.username, 'acan');
    expect(data.incoming.single.createdAgo, '2 jam lalu');
    expect(data.outgoing, isEmpty);
    expect(data.results.single.status, 'received');
  });

  test('CommunityMapData membaca pin kantin dan daftar fakultas', () {
    final data = CommunityMapData.fromJson({
      'range': 'week',
      'faculty': '',
      'faculties': ['Fasilkom', 'Teknik'],
      'canteens': [
        {'id': 1, 'name': 'Kancil', 'faculty': 'Fasilkom', 'lat': -6.370254, 'lng': 106.827638,
         'post_count': 4, 'avg_co2': 520, 'status': 'green'},
        {'id': 2, 'name': 'Kantek', 'faculty': 'Teknik', 'lat': -6, 'lng': 106,
         'post_count': 0, 'avg_co2': null, 'status': 'none'},
      ],
    });
    expect(data.faculties, ['Fasilkom', 'Teknik']);
    expect(data.canteens.first.postCount, 4);
    expect(data.canteens.last.lat, -6.0); // angka bulat dari JSON tetap jadi double
    expect(data.canteens.last.avgCo2, isNull);
  });

  test('CanteenPostsPage membaca ringkasan, foto, dan penanda halaman berikutnya', () {
    final page = CanteenPostsPage.fromJson({
      'canteen': {'id': 1, 'name': 'Kancil', 'faculty': 'Fasilkom'},
      'summary': {'post_count': 21, 'avg_co2': 600, 'avg_price': null},
      'posts': [
        {'id': 7, 'photo_url': 'https://x/7.jpg', 'food_name': 'Gado-gado', 'price': 12000, 'co2': 320,
         'status': 'green', 'username': 'nami', 'time_ago': 'baru saja', 'is_mine': true},
      ],
      'page': 1,
      'has_more': true,
    });
    expect(page.canteenName, 'Kancil');
    expect(page.avgPrice, isNull);
    expect(page.posts.single.isMine, isTrue);
    expect(page.hasMore, isTrue);
  });

  test('NearestResult menjelaskan hasil deteksi lokasi seperti di web', () {
    final candidates = [
      {'id': 1, 'name': 'Kancil', 'faculty': 'Fasilkom', 'distance_m': 12},
      {'id': 2, 'name': 'Dallas', 'faculty': 'FMIPA', 'distance_m': 30},
    ];
    final found = NearestResult.fromJson({'recommended': 1, 'reason': '', 'candidates': candidates});
    expect(found.describe(), 'Kamu sepertinya di Kancil (12 m). Ganti kalau salah.');
    final ambiguous = NearestResult.fromJson({'recommended': null, 'reason': 'ambiguous', 'candidates': candidates});
    expect(ambiguous.describe(), 'Kamu dekat Kancil (12 m) dan Dallas (30 m). Pilih salah satu.');
    final far = NearestResult.fromJson({'recommended': null, 'reason': 'far', 'candidates': candidates});
    expect(far.describe(), contains('tidak di kantin'));
  });

  test('ShareableLog menandai log yang sudah dibagikan', () {
    final log = ShareableLog.fromJson(
        {'id': 3, 'name': 'Nasi putih', 'co2_grams': 240, 'time_ago': 'baru saja', 'shared': true});
    expect(log.co2Grams, 240.0);
    expect(log.shared, isTrue);
  });
}
