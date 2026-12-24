import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

import 'models/story_models.dart';
import 'services/story_service.dart';
import 'widgets/story_async_view.dart';

class StoryDetailScreen extends StatelessWidget {
  final int bab;
  final String title;

  const StoryDetailScreen({super.key, required this.bab, required this.title});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final request = context.watch<CookieRequest>();
    final service = StoryService(request);

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        title: Text('Bab $bab: $title'),
        backgroundColor: t.bg,
        foregroundColor: t.text,
        actions: [
          IconButton(
            tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
            icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
            onPressed: () => ChScope.ctrl(context).toggle(),
          ),
        ],
      ),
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
    final t = ChScope.of(context);
    return Card(
      color: t.surface,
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
    final t = ChScope.of(context);
    return Text(
      text,
      style: TextStyle(
        color: t.tealText,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  Widget _dialogue(String speaker, String text, Color color) {
    final t = ChScope.of(context);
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
          Text(text, style: TextStyle(height: 1.5, color: t.text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final pages = _pages;
    final index = _index.clamp(0, pages.length - 1).toInt();
    final page = pages[index];
    final last = index == pages.length - 1;

    final storyContent = _card([
      _label(
        '${_scenes[page.scene] ?? page.scene} · '
        '${(index + 1).toString().padLeft(2, '0')}',
      ),
      const SizedBox(height: 10),

      Text(
        page.title,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: t.text,
        ),
      ),
      const SizedBox(height: 12),

      Text(
        page.narration,
        style: TextStyle(fontSize: 15, height: 1.7, color: t.text2),
      ),
      const SizedBox(height: 20),

      // Ilustrasi Alya dan Tunas
      if (_scenes.containsKey(page.scene))
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 2,
            child: Image.asset(
              'assets/images/story-scene-${page.scene}.png',
              fit: BoxFit.contain,
              semanticLabel:
                  'Ilustrasi ${_scenes[page.scene]} bersama Alya dan Tunas',
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: t.surface2,
                  child: Center(child: Icon(Icons.broken_image_outlined)),
                );
              },
            ),
          ),
        ),

      const SizedBox(height: 20),

      // Dialog Alya
      _dialogue(page.speakerOne, page.dialogueOne, t.surface2),

      const SizedBox(height: 12),

      // Dialog Tunas
      _dialogue(
        page.speakerTwo,
        page.dialogueTwo,
        t.isDark ? t.surface : ChC.teal50,
      ),
    ]);

    final educationContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card([
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: _teal,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 16),

          _label('BAWA PULANG IDE INI'),

          const SizedBox(height: 10),

          Text(
            'Satu hal untuk diingat',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: t.text,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            page.takeaway,
            style: TextStyle(fontSize: 15, height: 1.7, color: t.text),
          ),

          const Divider(height: 32),

          _label('COBA LANGKAH KECIL'),

          const SizedBox(height: 10),

          Text(
            page.action,
            style: TextStyle(fontSize: 15, height: 1.7, color: t.text),
          ),
        ]),

        const SizedBox(height: 12),

        // Daftar halaman
        Card(
          color: t.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            title: const Text(
              'Daftar halaman',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              for (var i = 0; i < pages.length; i++)
                ListTile(
                  selected: i == index,
                  selectedColor: _teal,
                  selectedTileColor: t.surface2,
                  leading: Text('${i + 1}'.padLeft(2, '0')),
                  title: Text(pages[i].title),
                  trailing: i == index
                      ? const Icon(Icons.check_circle_outline)
                      : null,
                  onTap: () => _go(i),
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Referensi edukasi
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tokoh dan percakapan adalah rekaan '
                'untuk cerita edukatif.',
                style: TextStyle(fontSize: 12, height: 1.6, color: t.text2),
              ),

              if (page.sourceLabel.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Referensi: ${page.sourceLabel}',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: _teal,
                  ),
                ),
              ],

              if (page.sourceUrl.isNotEmpty) ...[
                const SizedBox(height: 6),
                SelectableText(
                  page.sourceUrl,
                  style: TextStyle(fontSize: 11, color: t.tealText),
                ),

                TextButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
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
              ],
            ],
          ),
        ),
      ],
    );

    final navigation = Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: t.surface,
              foregroundColor: t.tealText,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              if (index == 0) {
                Navigator.of(context).pop();
              } else {
                _go(index - 1);
              }
            },
            child: Text(
              index == 0 ? '← Daftar bab' : '← Sebelumnya',
              textAlign: TextAlign.center,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '${index + 1} / ${pages.length}',
            style: TextStyle(fontWeight: FontWeight.bold, color: t.tealText),
          ),
        ),

        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              if (last) {
                Navigator.of(context).pop();
              } else {
                _go(index + 1);
              }
            },
            child: Text(
              last ? 'Selesai' : 'Selanjutnya →',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );

    // Rekomendasi bab berikutnya
    final recommendation = last && _nextCatalog != null
        ? FutureBuilder<StoryCatalog>(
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

                Text(
                  comic.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                if (comic.isUnlocked)
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _green),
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
          )
        : const SizedBox.shrink();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 20 : 4,
                vertical: 12,
              ),
              child: Column(
                key: _top,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Semua cerita'),
                    ),
                  ),

                  const SizedBox(height: 8),

                  _label('BAB ${widget.detail.comic.bab}'),

                  const SizedBox(height: 6),

                  Text(
                    widget.detail.comic.title,
                    style: TextStyle(
                      fontSize: isWide ? 30 : 24,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Halaman ${index + 1} dari ${pages.length}',
                    textAlign: TextAlign.end,
                    style: TextStyle(color: t.text2, fontSize: 13),
                  ),

                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (index + 1) / pages.length,
                    color: _teal,
                    backgroundColor: t.surface2,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 22),
                  // Layout responsif
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              storyContent,
                              const SizedBox(height: 16),
                              navigation,
                              const SizedBox(height: 16),
                              recommendation,
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(child: educationContent),
                      ],
                    )
                  else ...[
                    storyContent,
                    const SizedBox(height: 16),
                    educationContent,
                    const SizedBox(height: 20),
                    navigation,
                    const SizedBox(height: 16),
                    recommendation,
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
