import 'package:material_ui/material_ui.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/social_theme.dart';
import 'photo_viewer.dart';

/// Panel kantin (muncul dari bawah saat pin dipencet), sama dengan #canteenPanel di web:
/// nama kantin, ringkasan (jumlah foto, rata-rata harga & CO2), galeri foto, tombol "Muat lagi".
///
/// Mengembalikan true lewat Navigator.pop kalau ada foto yang dihapus, supaya peta dimuat ulang.
class CanteenPanel extends StatefulWidget {
  final SocialService service;
  final int canteenId;
  final String range;

  const CanteenPanel({super.key, required this.service, required this.canteenId, required this.range});

  @override
  State<CanteenPanel> createState() => _CanteenPanelState();
}

class _CanteenPanelState extends State<CanteenPanel> {
  CanteenPostsPage? _summary; // halaman terakhir (ringkasan selalu sama di semua halaman)
  final List<CommunityPost> _posts = [];
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  bool _changed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.service.fetchCanteenPosts(widget.canteenId, range: widget.range);
      if (!mounted) return;
      setState(() {
        _summary = page;
        _page = 1;
        _posts
          ..clear()
          ..addAll(page.posts);
        _loading = false;
      });
    } on SocialApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  /// Event tombol "Muat lagi": ambil halaman berikutnya (20 foto per halaman).
  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final page = await widget.service.fetchCanteenPosts(widget.canteenId, range: widget.range, page: _page + 1);
      if (!mounted) return;
      setState(() {
        _summary = page;
        _page = page.page;
        _posts.addAll(page.posts);
      });
    } on SocialApiException catch (e) {
      if (mounted) showSocialSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _openPhoto(int index) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PhotoViewer(posts: List.of(_posts), initialIndex: index, service: widget.service),
      ),
    );
    if (deleted == true && mounted) {
      _changed = true;
      _loadFirst();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // Kirim tanda "ada perubahan" ke peta saat panel ditutup dengan tombol kembali.
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: SocialColors.bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: SocialColors.shadowDark, borderRadius: BorderRadius.circular(9)),
                ),
              ),
              const SizedBox(height: 12),
              ..._buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody() {
    if (_loading) {
      return const [Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))];
    }
    if (_error != null) {
      return [
        EmptyState(
          title: 'Gagal memuat foto',
          message: _error!,
          mascot: 'sedih.png',
          actionLabel: 'Coba lagi',
          actionIcon: Icons.refresh,
          onAction: _loadFirst,
        ),
      ];
    }
    final s = _summary!;
    return [
      Row(
        children: [
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 10,
              children: [
                Text(s.canteenName, style: SocialText.fredoka(22)),
                Text(s.faculty, style: SocialText.nunito(14, color: SocialColors.text2)),
              ],
            ),
          ),
          NeuButton(
            label: 'Tutup',
            icon: Icons.close,
            small: true,
            kind: NeuButtonKind.ghost,
            onPressed: () => Navigator.pop(context, _changed),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        InfoChip('${s.postCount} foto'),
        InfoChip(s.avgPrice != null ? 'Rata-rata ${rupiah(s.avgPrice!)}' : 'Harga belum ada'),
        InfoChip(s.avgCo2 != null ? 'Rata-rata ${s.avgCo2} g CO₂' : 'CO₂ belum ada'),
      ]),
      const SizedBox(height: 16),
      if (_posts.isEmpty)
        const EmptyState(
          title: 'Belum ada foto',
          message: 'Belum ada yang membagikan makanan dari kantin ini di rentang waktu ini.',
          mascot: 'menjelajah.png',
        )
      else
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _posts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (context, index) => _PostCard(post: _posts[index], onTap: () => _openPhoto(index)),
        ),
      if (s.hasMore) ...[
        const SizedBox(height: 16),
        Center(
          child: NeuButton(
            label: _loadingMore ? 'Memuat…' : 'Muat lagi',
            kind: NeuButtonKind.ghost,
            onPressed: _loadingMore ? null : _loadMore,
          ),
        ),
      ],
    ];
  }
}

/// Kartu foto di galeri panel (.cp-card di web).
class _PostCard extends StatelessWidget {
  final CommunityPost post;
  final VoidCallback onTap;

  const _PostCard({required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SocialColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: raisedShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 1, child: PostImage(post.photoUrl)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.foodName.isEmpty ? 'Tanpa nama' : post.foodName,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: SocialText.nunito(14, weight: FontWeight.w800)),
                    Text(post.price != null ? rupiah(post.price!) : 'Harga tidak diisi',
                        style: SocialText.nunito(12, color: SocialColors.text2)),
                    const SizedBox(height: 4),
                    Co2Pill(post.co2, post.status),
                    const Spacer(),
                    Text('${post.username} · ${post.timeAgo}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: SocialText.nunito(11.5, color: SocialColors.text2)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto dari server dengan tampilan saat memuat / gagal dimuat.
class PostImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const PostImage(this.url, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: SocialColors.bg,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, color: SocialColors.text2),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              color: SocialColors.bg,
              alignment: Alignment.center,
              child: const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
