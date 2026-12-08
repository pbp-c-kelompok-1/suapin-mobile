import 'package:material_ui/material_ui.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/social_theme.dart';
import 'canteen_panel.dart';

/// Tampilan foto besar bergaya story (lightbox di web): geser kiri/kanan untuk foto lain,
/// keterangan di bawah (nama, harga, CO2, username, waktu, urutan foto).
/// Foto milik sendiri bisa dihapus; mengembalikan true lewat Navigator.pop kalau ada yang dihapus.
class PhotoViewer extends StatefulWidget {
  final List<CommunityPost> posts;
  final int initialIndex;
  final SocialService service;

  const PhotoViewer({super.key, required this.posts, required this.initialIndex, required this.service});

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _deleting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final next = (_index + delta) % widget.posts.length; // berputar seperti di web
    _controller.animateToPage(next < 0 ? next + widget.posts.length : next,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  /// Event tombol Hapus: konfirmasi dulu, lalu panggil API (server mengecek kepemilikan).
  Future<void> _delete(CommunityPost post) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Hapus foto?', style: SocialText.fredoka(20)),
        content: Text('Foto "${post.foodName.isEmpty ? 'Tanpa nama' : post.foodName}" akan hilang dari peta Community.',
            style: SocialText.nunito(14)),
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
    if (yes != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      final result = await widget.service.deletePost(post.id);
      if (!mounted) return;
      showSocialSnack(context, result.message, error: !result.ok);
      if (result.ok) Navigator.pop(context, true);
    } on SocialApiException catch (e) {
      if (mounted) showSocialSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.posts[_index];
    return Scaffold(
      backgroundColor: const Color(0xFF0A1412),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${_index + 1}/${widget.posts.length}', style: SocialText.fredoka(18, color: Colors.white)),
        actions: [
          if (post.isMine)
            IconButton(
              tooltip: 'Hapus foto ini',
              onPressed: _deleting ? null : () => _delete(post),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: widget.posts.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => InteractiveViewer(
                    child: PostImage(widget.posts[i].photoUrl, fit: BoxFit.contain),
                  ),
                ),
                if (widget.posts.length > 1) ...[
                  Positioned(left: 8, child: _NavButton(icon: Icons.chevron_left, onTap: () => _go(-1))),
                  Positioned(right: 8, child: _NavButton(icon: Icons.chevron_right, onTap: () => _go(1))),
                ],
              ],
            ),
          ),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: SocialColors.surface, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.foodName.isEmpty ? 'Tanpa nama' : post.foodName, style: SocialText.nunito(17, weight: FontWeight.w800)),
                const SizedBox(height: 6),
                Row(children: [
                  Text(post.price != null ? rupiah(post.price!) : 'Harga tidak diisi',
                      style: SocialText.nunito(13, color: SocialColors.text2)),
                  const SizedBox(width: 10),
                  Co2Pill(post.co2, post.status),
                ]),
                const SizedBox(height: 6),
                Text('${post.username} · ${post.timeAgo}', style: SocialText.nunito(13, color: SocialColors.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SocialColors.surface,
      shape: const CircleBorder(),
      elevation: 4,
      child: IconButton(onPressed: onTap, icon: Icon(icon, color: SocialColors.text)),
    );
  }
}
