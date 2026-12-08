import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/login_prompt.dart';
import '../widgets/social_theme.dart';

/// Tab "Peringkat": leaderboard CO2 sepanjang waktu dengan lingkup Teman / Kampus / Nasional.
///
/// Tampilan dan teksnya mengikuti halaman Peringkat di web (social/leaderboard.html).
/// Alur: pilih lingkup (event) -> _load() memanggil API secara asinkron -> FutureBuilder
/// menampilkan loading / error / daftar peringkat dari JSON.
class LeaderboardTab extends StatefulWidget {
  /// Pindah ke tab lain di halaman Social (1 = Campus War, 2 = Teman).
  final ValueChanged<int> onOpenTab;

  /// Service API; null = dibuat dari CookieRequest aplikasi (diisi versi palsu saat widget test).
  final SocialService? service;

  const LeaderboardTab({super.key, required this.onOpenTab, this.service});

  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<LeaderboardTab> {
  static const _scopes = {'friends': 'Teman', 'campus': 'Kampus', 'national': 'Nasional'};

  late final SocialService _service;
  String _tab = 'national';
  late Future<LeaderboardData> _future;

  @override
  void initState() {
    super.initState();
    // context.read -> ambil CookieRequest yang dibagikan lewat Provider di main.dart.
    _service = widget.service ?? SocialService.fromRequest(context.read<CookieRequest>());
    _future = _service.fetchLeaderboard(_tab);
  }

  /// Muat ulang data; dipanggil saat ganti lingkup, setelah login, atau tarik-untuk-refresh.
  Future<void> _load() async {
    final future = _service.fetchLeaderboard(_tab);
    // Pakai blok { } (bukan =>) supaya closure setState tidak mengembalikan Future,
    // karena Flutter melarang setState menerima fungsi yang mengembalikan Future.
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder; di sini cukup mengakhiri animasi refresh.
    }
  }

  void _selectTab(String tab) {
    if (tab == _tab) return;
    _tab = tab; // tab langsung terlihat aktif (optimistic), datanya menyusul
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          NeuCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHead('Leaderboard sepanjang waktu', subtitle: 'rata-rata emisi per scan'),
                FutureBuilder<LeaderboardData>(
                  future: _future,
                  builder: (context, snapshot) => Text(
                    'Makin kecil emisi rata-rata per scan, makin tinggi peringkatmu. '
                    'Minimal ${snapshot.data?.minScans ?? 3} scan untuk masuk peringkat.',
                    style: SocialText.nunito(13, color: SocialColors.text2),
                  ),
                ),
                const SizedBox(height: 14),
                // Widget input: pilihan lingkup peringkat.
                PillTabs(options: _scopes, selected: _tab, onChanged: _selectTab),
                const SizedBox(height: 16),
                FutureBuilder<LeaderboardData>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(36),
                        child: Center(child: CircularProgressIndicator(color: SocialColors.teal500)),
                      );
                    }
                    if (snapshot.hasError) {
                      return EmptyState(
                        title: 'Gagal memuat peringkat',
                        message: snapshot.error.toString(),
                        mascot: 'sedih.png',
                        actionLabel: 'Coba lagi',
                        actionIcon: Icons.refresh,
                        onAction: _load,
                      );
                    }
                    return _buildRanking(snapshot.data!);
                  },
                ),
              ],
            ),
          ),
          // Tombol pintasan seperti di bawah leaderboard web.
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              NeuButton(
                label: 'Lihat Campus War',
                icon: Icons.emoji_events_outlined,
                kind: NeuButtonKind.ghost,
                onPressed: () => widget.onOpenTab(1),
              ),
              NeuButton(
                label: 'Kelola teman',
                icon: Icons.person_add_alt_1_outlined,
                kind: NeuButtonKind.ghost,
                onPressed: () => widget.onOpenTab(2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRanking(LeaderboardData data) {
    // Pesan khusus kalau daftar kosong karena suatu alasan (lihat `reason` di api_views.py).
    switch (data.reason) {
      case 'login':
        return LoginPrompt(
          message: 'Login untuk melihat peringkat teman dan teman sekampusmu.',
          onLoggedIn: _load,
        );
      case 'campus':
        return EmptyState(
          title: 'Kamu belum memilih kampus',
          message: 'Pilih kampus dulu supaya bisa bersaing dengan teman sekampus.',
          actionLabel: 'Pilih kampus',
          actionIcon: Icons.apartment,
          onAction: () => widget.onOpenTab(1),
        );
      case 'no_friends':
        return EmptyState(
          title: 'Belum punya teman',
          message: 'Tambahkan teman dulu supaya bisa bersaing dengan mereka.',
          actionLabel: 'Cari teman',
          actionIcon: Icons.person_add_alt_1,
          onAction: () => widget.onOpenTab(2),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_service.loggedIn && data.scansNeeded > 0)
          MessageBanner('Kamu baru punya ${data.myScans} scan. '
              'Butuh ${data.scansNeeded} scan lagi untuk masuk peringkat.'),
        if (data.results.isEmpty)
          EmptyState(
            title: 'Belum ada yang masuk peringkat',
            message: 'Peringkat muncul setelah ada yang punya minimal ${data.minScans} scan. '
                'Yuk mulai scan makananmu!',
            mascot: 'memindai.png',
          ),
        for (final entry in data.results) ...[
          if (entry.gap)
            Center(child: Text('⋯', style: SocialText.nunito(20, weight: FontWeight.w800, color: SocialColors.text2))),
          RankRow(
            highlight: entry.isMe,
            leading: [PosBadge(entry.pos), InitialAvatar(entry.username)],
            title: entry.isMe ? '${entry.username} (kamu)' : entry.username,
            subtitle: '${entry.campus ?? 'Belum pilih kampus'} · ${entry.scans} scan',
            trailing: ValueLabel(
              '${entry.avgCo2}',
              'g CO₂/scan',
              note: 'total ${entry.totalKg} kg',
              color: SocialColors.status(SocialColors.statusOf(entry.avgCo2)),
            ),
          ),
        ],
      ],
    );
  }
}
