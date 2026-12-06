import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'models/story_models.dart';
import 'services/story_service.dart';
import 'widgets/story_async_view.dart';

class StoryDetailScreen extends StatelessWidget {
  final int bab;
  final String title;

  const StoryDetailScreen({super.key, required this.bab, required this.title});

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();
    final service = StoryService(request);

    return Scaffold(
      backgroundColor: const Color(0xFFE7F5EE),
      appBar: AppBar(title: Text('Bab $bab: $title')),
      body: StoryAsyncView<StoryDetail>(
        key: ObjectKey(request),
        load: () => service.fetchChapter(bab),
        children: (context, detail) => [
          if (detail.pages.isEmpty)
            const StoryMessage(
              icon: Icons.menu_book_outlined,
              title: 'Halaman belum tersedia',
              message: 'Bab ini belum memiliki konten untuk dibaca.',
            )
          else
            _Reader(
              key: ValueKey(detail.comic.id),
              detail: detail,
              service: service,
            ),
        ],
      ),
    );
  }
}

class _Reader extends StatefulWidget {
  final StoryDetail detail;
  final StoryService service;

  const _Reader({super.key, required this.detail, required this.service});

  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  static const _teal = Color(0xFF0C7775);
  static const _green = Color(0xFF1DA653);

  static const _scenes = {
    'canteen': 'Kantin kampus',
    'farm': 'Sawah dan kebun',
    'kitchen': 'Dapur',
    'market': 'Pasar bahan pangan',
    'journey': 'Perjalanan bahan makanan',
    'garden': 'Kebun kampus',
  };

  int _index = 0;

  Future<StoryCatalog>? _nextCatalog;

  final _top = GlobalKey();

  List<StoryPage> get _pages =>
      [...widget.detail.pages]
        ..sort((a, b) => a.position.compareTo(b.position));

  @override
  void initState() {
    super.initState();

    if (_pages.length == 1) {
      _nextCatalog = widget.service.fetchComics();
    }
  }

  void _go(int index) {
    if (index < 0 || index >= _pages.length) return;

    setState(() {
      _index = index;

      if (index == _pages.length - 1) {
        _nextCatalog ??= widget.service.fetchComics();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _top.currentContext;

      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 220),
        );
      }
    });
  }

  Widget _card(List<Widget> children) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _teal,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  Widget _dialogue(String speaker, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(speaker),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final index = _index.clamp(0, pages.length - 1).toInt();
    final page = pages[index];
    final last = index == pages.length - 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          key: _top,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kembali ke daftar cerita
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Semua cerita'),
            ),

            // Judul chapter
            _label('BAB ${widget.detail.comic.bab}'),

            Text(
              widget.detail.comic.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            // Progress membaca
            Text(
              'Halaman ${index + 1} dari ${pages.length}',
              textAlign: TextAlign.end,
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: (index + 1) / pages.length,
              color: _teal,
              backgroundColor: const Color(0xFFD9EBE3),
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 16),

            // Konten utama cerita
            _card([
              _label(
                '${_scenes[page.scene] ?? page.scene} · '
                '${(index + 1).toString().padLeft(2, '0')}',
              ),

              const SizedBox(height: 8),

              Text(
                page.title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Text(page.narration, style: const TextStyle(height: 1.6)),

              const SizedBox(height: 16),

              // Ilustrasi berdasarkan scene dari Django
              if (_scenes.containsKey(page.scene))
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/story-scene-${page.scene}.png',
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Ilustrasi ${_scenes[page.scene]} '
                        'bersama Alya dan Tunas',
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 100,
                        child: Center(child: Icon(Icons.broken_image_outlined)),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              // Dialog karakter pertama
              _dialogue(
                page.speakerOne,
                page.dialogueOne,
                const Color(0xFFF1F9F6),
              ),

              const SizedBox(height: 12),

              // Dialog karakter kedua
              _dialogue(
                page.speakerTwo,
                page.dialogueTwo,
                const Color(0xFFE7F5EE),
              ),
            ]),

            const SizedBox(height: 12),

            // Pesan edukasi
            _card([
              _label('BAWA PULANG IDE INI'),

              const SizedBox(height: 8),

              const Text(
                'Satu hal untuk diingat',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(page.takeaway),

              const Divider(height: 28),

              _label('COBA LANGKAH KECIL'),

              const SizedBox(height: 8),

              Text(page.action),
            ]),

            // Daftar halaman dalam chapter
            Card(
              color: Colors.white,
              child: ExpansionTile(
                title: const Text('Daftar halaman'),
                children: [
                  for (var i = 0; i < pages.length; i++)
                    ListTile(
                      selected: i == index,
                      leading: Text('${i + 1}'),
                      title: Text(pages[i].title),
                      trailing: i == index
                          ? const Icon(Icons.check_circle_outline)
                          : null,
                      onTap: () => _go(i),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Referensi edukasi
            const Text(
              'Tokoh dan percakapan adalah rekaan '
              'untuk cerita edukatif.',
            ),

            if (page.sourceLabel.isNotEmpty)
              Text('Referensi: ${page.sourceLabel}'),

            if (page.sourceUrl.isNotEmpty) ...[
              SelectableText(page.sourceUrl),

              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin tautan referensi'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: page.sourceUrl),
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tautan disalin')),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Navigasi halaman
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (index == 0) {
                        Navigator.of(context).pop();
                      } else {
                        _go(index - 1);
                      }
                    },
                    child: Text(index == 0 ? 'Daftar bab' : 'Sebelumnya'),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('${index + 1}/${pages.length}'),
                ),

                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    onPressed: () {
                      if (last) {
                        Navigator.of(context).pop();
                      } else {
                        _go(index + 1);
                      }
                    },
                    child: Text(last ? 'Selesai' : 'Selanjutnya'),
                  ),
                ),
              ],
            ),

            // Rekomendasi chapter berikutnya
            if (last && _nextCatalog != null) ...[
              const SizedBox(height: 12),

              FutureBuilder<StoryCatalog>(
                future: _nextCatalog,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return TextButton(
                      onPressed: () {
                        setState(() {
                          _nextCatalog = widget.service.fetchComics();
                        });
                      },
                      child: const Text('Coba muat bab berikutnya'),
                    );
                  }

                  final next =
                      snapshot.data!.comics
                          .where((comic) => comic.bab > widget.detail.comic.bab)
                          .toList()
                        ..sort((a, b) => a.bab.compareTo(b.bab));

                  if (next.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final comic = next.first;

                  return _card([
                    _label('BAB BERIKUTNYA'),

                    const SizedBox(height: 8),

                    Text(comic.title),

                    if (comic.isUnlocked)
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => StoryDetailScreen(
                                bab: comic.bab,
                                title: comic.title,
                              ),
                            ),
                          );
                        },
                        child: Text('Lanjut Bab ${comic.bab}'),
                      )
                    else
                      Text('Terbuka di Level ${comic.unlockLevel}'),
                  ]);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
