import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> with SingleTickerProviderStateMixin {
  static const Color _teal = Color(0xFF0F766E);
  static const Color _lightTeal = Color(0xFF14B8A6);

  late TabController _tabController;
  bool _loading = true;
  List<dynamic> _comics = [];
  List<dynamic> _challenges = [];

  String get _baseUrl => kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchStoryData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchStoryData() async {
    final request = context.read<CookieRequest>();
    setState(() => _loading = true);

    try {
      final comicRes = await request.get('$_baseUrl/story/api/comics/');
      final chRes = await request.get('$_baseUrl/story/api/challenges/');
      setState(() {
        _comics = comicRes is List ? comicRes : [];
        _challenges = chRes is List ? chRes : [];
        _loading = false;
      });
    } catch (_) {
      // Fallback demo comics & challenges
      setState(() {
        _comics = [
          {
            'bab': 1,
            'title': 'Awal Mula di Kantin Kampus',
            'description': 'Alya dan Tunas meneliti piring makan siang dan jejak karbonnya.',
            'unlock_level': 1,
            'total_pages': 4,
            'is_unlocked': true,
          },
          {
            'bab': 2,
            'title': 'Dari Sawah ke Meja Makan',
            'description': 'Perjalanan panjang bahan baku pangan dan emisi transportasinya.',
            'unlock_level': 2,
            'total_pages': 5,
            'is_unlocked': true,
          },
          {
            'bab': 3,
            'title': 'Misteri Dapur Ramah Lingkungan',
            'description': 'Memilih menu lokal rendah karbon bersama kawan-kawan.',
            'unlock_level': 4,
            'total_pages': 4,
            'is_unlocked': false,
          },
          {
            'bab': 4,
            'title': 'Pasar Tradisional vs Supermarket',
            'description': 'Mengenal kemasan plastik dan rantai pasok pangan berkelanjutan.',
            'unlock_level': 6,
            'total_pages': 6,
            'is_unlocked': false,
          },
        ];
        _challenges = [
          {
            'challenger_name': 'iqbal',
            'opponent_name': 'Kamu',
            'metric': 'Emisi CO₂ terendah',
            'duration_days': 7,
            'status': 'active',
          },
          {
            'challenger_name': 'ziad',
            'opponent_name': 'Kamu',
            'metric': 'Scan terbanyak',
            'duration_days': 3,
            'status': 'finished',
            'winner_name': 'Kamu',
          },
        ];
        _loading = false;
      });
    }
  }

  void _openComicReader(Map<String, dynamic> comic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.auto_stories, color: _teal),
            const SizedBox(width: 8),
            Expanded(child: Text('Bab ${comic['bab']}: ${comic['title']}')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.menu_book_rounded, size: 64, color: _teal),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                comic['description'] ?? 'Cerita komik edukasi Suap.in.',
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pesan Edukasi: Setiap piring lokal yang kamu pilih memangkas 300g CO2!',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Story & Duel 1v1', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: _teal,
          unselectedLabelColor: Colors.grey,
          indicatorColor: _teal,
          tabs: const [
            Tab(icon: Icon(Icons.menu_book), text: 'Bab Komik'),
            Tab(icon: Icon(Icons.sports_esports), text: 'Duel 1v1'),
          ],
        ),
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildComicsTab(),
                _buildChallengesTab(),
              ],
            ),
    );
  }

  Widget _buildComicsTab() {
    return RefreshIndicator(
      onRefresh: _fetchStoryData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _comics.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final c = _comics[index] as Map<String, dynamic>;
          final bool unlocked = c['is_unlocked'] == true;
          final bab = c['bab'] ?? (index + 1);
          final title = c['title'] ?? 'Bab Cerita';
          final desc = c['description'] ?? '';
          final unlockLevel = c['unlock_level'] ?? 1;
          final totalPages = c['total_pages'] ?? 1;

          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: unlocked ? _teal.withValues(alpha: 0.4) : Colors.grey.shade300,
                width: unlocked ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: unlocked
                  ? () => _openComicReader(c)
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Bab ini terkunci. Butuh Level $unlockLevel untuk membuka!')),
                      );
                    },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: unlocked ? _teal.withValues(alpha: 0.12) : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Icon(
                          unlocked ? Icons.auto_stories : Icons.lock,
                          color: unlocked ? _teal : Colors.grey.shade500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Bab $bab',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: unlocked ? _lightTeal : Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: unlocked ? Colors.green.shade50 : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  unlocked ? '$totalPages Halaman' : 'Lv. $unlockLevel',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: unlocked ? Colors.green.shade700 : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: unlocked ? Colors.black87 : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            desc,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      unlocked ? Icons.arrow_forward_ios : Icons.lock_outline,
                      size: 16,
                      color: unlocked ? _teal : Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChallengesTab() {
    return RefreshIndicator(
      onRefresh: _fetchStoryData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_teal, _lightTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tantang Temanmu!',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'Adu jejak karbon terendah atau jumlah scan makanan dalam duel 1 lawan 1.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Daftar Duel Saya',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (_challenges.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: Text('Belum ada tantangan aktif.', style: TextStyle(color: Colors.grey.shade600)),
            )
          else
            ..._challenges.map((ch) {
              final challenger = ch['challenger_name'] ?? 'Lawan';
              final opponent = ch['opponent_name'] ?? 'Kamu';
              final metric = ch['metric'] ?? 'Emisi terendah';
              final st = ch['status'] ?? 'pending';
              final winner = ch['winner_name'];

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: st == 'active' ? Colors.orange.shade50 : Colors.teal.shade50,
                        child: Icon(
                          st == 'active' ? Icons.sports_martial_arts : Icons.military_tech,
                          color: st == 'active' ? Colors.orange : _teal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$challenger vs $opponent', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text('Kategori: $metric', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            if (winner != null)
                              Text('Pemenang: $winner', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          st == 'active' ? 'Aktif' : (st == 'finished' ? 'Selesai' : 'Menunggu'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: st == 'active' ? Colors.orange.shade800 : Colors.grey.shade700,
                          ),
                        ),
                        backgroundColor: st == 'active' ? Colors.orange.shade50 : Colors.grey.shade100,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
