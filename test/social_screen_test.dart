// Widget test halaman Social tanpa internet: API Django diganti FakeHttp yang membalas JSON
// berbentuk sama dengan respons /social/api/... asli.
// Jalankan: flutter test test/social_screen_test.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/social/services/social_service.dart';
import 'package:suapin_mobile/modules/social/social_screen.dart';

class FakeHttp implements SocialHttp {
  @override
  bool loggedIn;
  final Map<String, dynamic> Function(String url) onGet;
  final List<String> posted = [];

  FakeHttp({required this.onGet, this.loggedIn = false});

  @override
  Future<dynamic> get(String url) async => onGet(url);

  @override
  Future<dynamic> postJson(String url, String body) async {
    posted.add('$url $body');
    return {'ok': true, 'message': 'Permintaan pertemanan dikirim ke budi.'};
  }
}

Map<String, dynamic> leaderboard(String tab) {
  if (tab == 'campus') {
    return {'tab': 'campus', 'min_scans': 3, 'my_scans': 0, 'scans_needed': 3, 'reason': 'campus', 'results': []};
  }
  return {
    'tab': tab,
    'min_scans': 3,
    'my_scans': 0,
    'scans_needed': 3,
    'reason': '',
    'results': [
      {'pos': 1, 'username': 'nami', 'campus': 'UI', 'scans': 3, 'avg_co2': 300, 'total_kg': 0.9,
       'is_me': false, 'gap': false},
      {'pos': 2, 'username': 'acan', 'campus': null, 'scans': 5, 'avg_co2': 1500, 'total_kg': 7.5,
       'is_me': false, 'gap': false},
    ],
  };
}

Future<void> pumpSocial(WidgetTester tester, FakeHttp http) async {
  // Layar tinggi supaya semua baris dibangun (ListView hanya membangun yang terlihat).
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: SocialScreen(service: SocialService(http))));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Peringkat menampilkan data dari API dan pesan saat belum pilih kampus', (tester) async {
    final http = FakeHttp(onGet: (url) {
      final tab = Uri.parse(url).queryParameters['tab'] ?? 'national';
      return leaderboard(tab);
    });
    await pumpSocial(tester, http);

    expect(find.text('Leaderboard sepanjang waktu'), findsOneWidget);
    expect(find.text('nami'), findsOneWidget);
    expect(find.text('acan'), findsOneWidget);
    expect(find.textContaining('300'), findsWidgets);

    await tester.tap(find.text('Kampus'));
    await tester.pumpAndSettle();
    expect(find.text('Kamu belum memilih kampus'), findsOneWidget);
  });

  testWidgets('Tab Teman meminta login kalau server membalas belum login', (tester) async {
    final http = FakeHttp(onGet: (url) {
      if (url.contains('/friends/')) return {'detail': 'Data autentikasi tidak diberikan.'};
      return leaderboard('national');
    });
    await pumpSocial(tester, http);

    await tester.tap(find.widgetWithText(Tab, 'Teman'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk dulu'), findsOneWidget);
  });

  testWidgets('Cari teman lalu kirim permintaan memanggil API POST', (tester) async {
    final http = FakeHttp(loggedIn: true, onGet: (url) {
      if (url.contains('/friends/')) {
        final q = Uri.parse(url).queryParameters['q'] ?? '';
        return {
          'q': q,
          'friends': [],
          'incoming': [],
          'outgoing': [],
          'results': q.isEmpty
              ? []
              : [
                  {'user': {'id': 2, 'username': 'budi', 'campus': 'UI'}, 'status': 'none', 'friendship_id': null},
                ],
        };
      }
      return leaderboard('national');
    });
    await pumpSocial(tester, http);

    await tester.tap(find.widgetWithText(Tab, 'Teman'));
    await tester.pumpAndSettle();
    expect(find.text('Belum punya teman'), findsOneWidget);

    // Cari kosong -> pesan validasi, tidak ada request POST.
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Ketik username yang ingin dicari dulu.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bud');
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('budi'), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(http.posted.single, contains('/social/api/friends/request/'));
    expect(http.posted.single, contains('"username":"budi"'));
    expect(find.text('Permintaan pertemanan dikirim ke budi.'), findsOneWidget);
  });
}
