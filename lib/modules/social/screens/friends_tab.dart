import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/login_prompt.dart';
import '../widgets/social_theme.dart';

/// Tab "Teman": cari user, kirim / terima / tolak / batalkan permintaan, dan hapus teman.
///
/// Susunan kartunya sama dengan halaman Teman di web (social/friends.html): Tambah teman,
/// Hasil pencarian, Permintaan masuk, Permintaan terkirim, Teman kamu.
/// Semua aksi memanggil API POST lalu memuat ulang daftar dari server, jadi tampilan selalu
/// sama dengan data di database.
class FriendsTab extends StatefulWidget {
  /// Pindah ke tab lain di halaman Social (0 = Peringkat).
  final ValueChanged<int> onOpenTab;

  /// Service API; null = dibuat dari CookieRequest aplikasi (diisi versi palsu saat widget test).
  final SocialService? service;

  const FriendsTab({super.key, required this.onOpenTab, this.service});

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  late final SocialService _service;
  final _searchController = TextEditingController();
  late Future<FriendsData> _future;
  String _query = ''; // kata kunci yang terakhir benar-benar dicari
  String? _message;
  bool _messageIsError = false;
  bool _busy = false; // true selama aksi POST berjalan -> tombol dinonaktifkan (cegah klik ganda)

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SocialService.fromRequest(context.read<CookieRequest>());
    _future = _service.fetchFriends();
  }

  @override
  void dispose() {
    _searchController.dispose(); // controller wajib dibuang supaya tidak bocor memori
    super.dispose();
  }

  Future<void> _load() async {
    final future = _service.fetchFriends(query: _query);
    // Pakai blok { } (bukan =>) supaya closure setState tidak mengembalikan Future,
    // karena Flutter melarang setState menerima fungsi yang mengembalikan Future.
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  /// Event tombol Cari / Enter di kolom pencarian.
  void _search() {
    final q = _searchController.text.trim();
    if (q.isEmpty) {
      setState(() {
        _message = 'Ketik username yang ingin dicari dulu.';
        _messageIsError = true;
        _query = '';
      });
      _load();
      return;
    }
    if (q.length > 50) {
      setState(() {
        _message = 'Username terlalu panjang (maksimal 50 karakter).';
        _messageIsError = true;
      });
      return;
    }
    setState(() {
      _query = q;
      _message = null;
    });
    _load();
  }

  /// Jalankan satu aksi (kirim/terima/tolak/hapus), tampilkan pesannya, lalu muat ulang daftar.
  Future<void> _run(Future<ActionResult> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await action();
      if (mounted) {
        setState(() {
          _message = result.message;
          _messageIsError = !result.ok;
        });
      }
    } on SocialApiException catch (e) {
      if (mounted) {
        setState(() {
          _message = e.message;
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) await _load();
  }

  Future<void> _confirmRemove(FriendItem friend) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Hapus teman?', style: SocialText.fredoka(20)),
        content: Text('Hapus ${friend.user.username} dari daftar teman?', style: SocialText.nunito(14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SocialColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes == true) await _run(() => _service.removeFriendship(friend.friendshipId));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: FutureBuilder<FriendsData>(
        future: _future,
        builder: (context, snapshot) {
          final children = <Widget>[];
          if (snapshot.connectionState != ConnectionState.done) {
            children.add(const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator(color: SocialColors.teal500)),
            ));
          } else if (snapshot.hasError) {
            final error = snapshot.error;
            final needsLogin = error is SocialApiException && error.needsLogin;
            children.add(NeuCard(
              child: needsLogin
                  ? LoginPrompt(
                      message: 'Fitur teman hanya untuk pengguna yang sudah masuk.',
                      onLoggedIn: _load,
                    )
                  : EmptyState(
                      title: 'Gagal memuat teman',
                      message: error.toString(),
                      mascot: 'sedih.png',
                      actionLabel: 'Coba lagi',
                      actionIcon: Icons.refresh,
                      onAction: _load,
                    ),
            ));
          } else {
            children.addAll(_buildContent(snapshot.data!));
          }
          return ListView(padding: const EdgeInsets.fromLTRB(16, 18, 16, 24), children: children);
        },
      ),
    );
  }

  List<Widget> _buildContent(FriendsData data) {
    return [
      NeuCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHead('Tambah teman', subtitle: 'cari berdasarkan username'),
            // Widget input: kolom pencarian username. Event: tekan Enter / tombol Cari.
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              maxLength: 50,
              style: SocialText.nunito(15),
              decoration: InputDecoration(
                hintText: 'Ketik username, misal: rian',
                counterText: '',
                filled: true,
                fillColor: SocialColors.bg,
                prefixIcon: const Icon(Icons.search, color: SocialColors.text2),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: NeuButton(label: 'Cari', icon: Icons.person_add_alt_1, onPressed: _search),
            ),
          ],
        ),
      ),
      if (_message != null) MessageBanner(_message!, error: _messageIsError),
      if (_query.isNotEmpty)
        NeuCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead('Hasil pencarian', subtitle: '"$_query"'),
              if (data.results.isEmpty)
                const EmptyState(
                  title: 'Tidak ada user dengan username itu',
                  message: 'Periksa lagi ejaan username temanmu.',
                ),
              for (final result in data.results)
                RankRow(
                  leading: [InitialAvatar(result.user.username)],
                  title: result.user.username,
                  subtitle: result.user.campus ?? 'Belum pilih kampus',
                  trailing: _searchAction(result),
                ),
            ],
          ),
        ),
      if (data.incoming.isNotEmpty)
        NeuCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead('Permintaan masuk', subtitle: '${data.incoming.length} orang'),
              for (final request in data.incoming)
                RankRow(
                  leading: [InitialAvatar(request.user.username, color: SocialColors.blue)],
                  title: request.user.username,
                  subtitle: request.createdAgo,
                  // Tombol diletakkan di bawah nama supaya tidak sesak di layar HP yang sempit.
                  bottom: Wrap(spacing: 8, runSpacing: 8, children: [
                    NeuButton(
                      label: 'Terima',
                      icon: Icons.check,
                      kind: NeuButtonKind.ok,
                      small: true,
                      onPressed: _busy ? null : () => _run(() => _service.respond(request.id, accept: true)),
                    ),
                    NeuButton(
                      label: 'Tolak',
                      kind: NeuButtonKind.ghost,
                      small: true,
                      onPressed: _busy ? null : () => _run(() => _service.respond(request.id, accept: false)),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      if (data.outgoing.isNotEmpty)
        NeuCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHead('Permintaan terkirim', subtitle: 'menunggu jawaban'),
              for (final request in data.outgoing)
                RankRow(
                  leading: [InitialAvatar(request.user.username, color: SocialColors.text2)],
                  title: request.user.username,
                  subtitle: 'dikirim ${request.createdAgo}',
                  trailing: NeuButton(
                    label: 'Batalkan',
                    kind: NeuButtonKind.ghost,
                    small: true,
                    onPressed: _busy ? null : () => _run(() => _service.removeFriendship(request.id)),
                  ),
                ),
            ],
          ),
        ),
      NeuCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHead('Teman kamu', subtitle: '${data.friends.length} teman · total XP'),
            if (data.friends.isEmpty)
              const EmptyState(
                title: 'Belum punya teman',
                message: 'Cari username temanmu di atas, lalu kirim permintaan pertemanan.',
                mascot: 'menyapa.png',
              ),
            for (final friend in data.friends)
              RankRow(
                leading: [InitialAvatar(friend.user.username)],
                title: friend.user.username,
                subtitle: friend.user.campus ?? 'Belum pilih kampus',
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  ValueLabel('${friend.xp}', 'XP'),
                  IconButton(
                    tooltip: 'Hapus ${friend.user.username} dari teman',
                    icon: const Icon(Icons.close, color: SocialColors.text2),
                    onPressed: _busy ? null : () => _confirmRemove(friend),
                  ),
                ]),
              ),
            if (data.friends.isNotEmpty) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: NeuButton(
                  label: 'Lihat peringkat teman',
                  icon: Icons.emoji_events_outlined,
                  kind: NeuButtonKind.ghost,
                  onPressed: () => widget.onOpenTab(0),
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  /// Tombol di hasil pencarian bergantung pada status hubungan (lihat friends.relation_status).
  Widget _searchAction(SearchResult result) {
    switch (result.status) {
      case 'friends':
        return Text('Sudah berteman', style: SocialText.nunito(12.5, weight: FontWeight.w800, color: SocialColors.text2));
      case 'sent':
        return Text('Menunggu jawaban', style: SocialText.nunito(12.5, weight: FontWeight.w800, color: SocialColors.text2));
      case 'received':
        return NeuButton(
          label: 'Terima',
          kind: NeuButtonKind.ok,
          small: true,
          onPressed: _busy || result.friendshipId == null
              ? null
              : () => _run(() => _service.respond(result.friendshipId!, accept: true)),
        );
      default:
        return NeuButton(
          label: 'Tambah',
          icon: Icons.person_add_alt_1,
          small: true,
          onPressed: _busy ? null : () => _run(() => _service.sendRequest(result.user.username)),
        );
    }
  }
}
