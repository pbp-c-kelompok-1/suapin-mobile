import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/services/badge_service.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';

/// Halaman koleksi lencana: cari, filter, urutkan, lencana terbuka vs terkunci,
/// dan form tambah/hapus lencana untuk staff. Mengikuti badges.html di versi web.
class BadgesPage extends StatefulWidget {
  const BadgesPage({super.key});

  @override
  State<BadgesPage> createState() => _BadgesPageState();
}

class _BadgesPageState extends State<BadgesPage> {
  static const Color _green = Color(0xFF16A34A);

  // Urutan entri = urutan di menu (sama dengan versi web).
  static const Map<String, String> _sortOptions = {
    'newest': 'Terbaru',
    'oldest': 'Terlama',
    'name-asc': 'Nama A–Z',
    'name-desc': 'Nama Z–A',
    'rarity-asc': 'Terlangka',
    'rarity-desc': 'Terumum',
  };
  static const Map<String, String> _filterOptions = {
    'all': 'Semua',
    'streak_duration': 'Streak',
    'scan_amount': 'Scan',
  };

  late final BadgeService _service;
  final TextEditingController _search = TextEditingController();

  bool _loading = true;
  BadgeApiException? _error;
  List<BadgeInfo> _unlocked = [];
  List<BadgeInfo> _locked = [];

  String _sort = 'rarity-desc';
  String _filter = 'all';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _service = BadgeService(context.read<CookieRequest>());
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final catalog = await _service.fetchBadges();
      if (!mounted) return;
      setState(() {
        _unlocked = catalog.unlocked;
        _locked = catalog.locked;
        _error = null;
        _loading = false;
      });
    } on BadgeApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  bool get _hasFilter => _query.trim().isNotEmpty || _filter != 'all';

  int _time(BadgeInfo b) => b.earnedAt?.millisecondsSinceEpoch ?? 0;

  int _compare(BadgeInfo a, BadgeInfo b, {required bool unlocked}) {
    int primary = 0;
    switch (_sort) {
      case 'newest':
        if (unlocked) primary = _time(b).compareTo(_time(a));
      case 'oldest':
        if (unlocked) primary = _time(a).compareTo(_time(b));
      case 'name-asc':
        primary = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      case 'name-desc':
        primary = b.name.toLowerCase().compareTo(a.name.toLowerCase());
      case 'rarity-asc': // terlangka dulu
        primary = b.rarity.compareTo(a.rarity);
      default: // rarity-desc: terumum dulu
        primary = a.rarity.compareTo(b.rarity);
    }
    if (primary != 0) return primary;

    final byType = a.criteriaType.compareTo(b.criteriaType);
    if (byType != 0) return byType;
    final byThreshold = a.threshold.compareTo(b.threshold);
    if (byThreshold != 0) return byThreshold;
    return a.name.compareTo(b.name);
  }

  List<BadgeInfo> _visible(List<BadgeInfo> source, {required bool unlocked}) {
    final q = _query.trim().toLowerCase();
    final items = source.where((b) {
      final matchesFilter = _filter == 'all' || b.criteriaType == _filter;
      final matchesQuery = q.isEmpty || b.name.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
    items.sort((a, b) => _compare(a, b, unlocked: unlocked));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: fredoka(15, Colors.black).fontFamily),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Lencana',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          ],
        ),
        backgroundColor: const Color(0xFFEAF7F1),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: _green))
            : RefreshIndicator(
                onRefresh: _load,
                child: _error != null ? _buildError(_error!) : _buildContent(),
              ),
      ),
    );
  }

  Widget _buildError(BadgeApiException error) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 48),
        Icon(
          error.needsLogin ? Icons.lock_outline : Icons.cloud_off_outlined,
          size: 56,
          color: _green,
        ),
        const SizedBox(height: 16),
        Text(
          error.needsLogin ? 'Masuk dulu' : 'Lencana gagal dimuat',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          error.message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _green),
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final total = _unlocked.length + _locked.length;
    final unlocked = _visible(_unlocked, unlocked: true);
    final locked = _visible(_locked, unlocked: false);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Koleksi lencana',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_unlocked.length}/$total dimiliki',
                style: const TextStyle(
                  color: Color(0xFF166534),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildToolbar(),
        const SizedBox(height: 16),
        if (unlocked.isNotEmpty)
          _buildSection(
            title: 'Lencana terbuka',
            icon: Icons.military_tech,
            iconColor: Colors.amber.shade700,
            items: unlocked,
          ),
        const SizedBox(height: 16),
        if (locked.isNotEmpty)
          _buildSection(
            title: 'Lencana terkunci',
            icon: Icons.lock_outline,
            iconColor: Colors.grey.shade500,
            items: locked,
          ),
        if (locked.isEmpty && unlocked.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              _hasFilter
                  ? 'Tidak ada lencana terkunci yang sesuai penelusuranmu.'
                  : 'Gagal memuat lencana.',
            ),
          ),
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          // Outer shadows
          const BoxShadow(
            color: Color(0x37000000),
            offset: Offset(5, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          _menuButton(
            tooltip: 'Urutkan lencana',
            icon: Icons.sort,
            active: false,
            options: _sortOptions,
            selected: _sort,
            onSelected: (value) => setState(() => _sort = value),
          ),
          const SizedBox(width: 8),
          _menuButton(
            tooltip: 'Filter lencana',
            icon: Icons.filter_list,
            active: _filter != 'all',
            options: _filterOptions,
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Telusuri lencana...',
                isDense: true,
                filled: true,
                fillColor: Color(0xFFEAF7F1),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuButton({
    required String tooltip,
    required IconData icon,
    required bool active,
    required Map<String, String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        for (final entry in options.entries)
          CheckedPopupMenuItem<String>(
            value: entry.key,
            checked: entry.key == selected,
            child: Text(entry.value),
          ),
      ],
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: active ? ChC.blue500 : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: active ? Colors.grey.shade300 : ChC.blue500),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<BadgeInfo> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          // Outer shadows
          const BoxShadow(
            color: Color(0x37000000),
            offset: Offset(5, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Total: ${items.length}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns = constraints.maxWidth >= 500 ? 5 : 3;

              final double spacing = 8;
              final double itemWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: 20,
                alignment: WrapAlignment.start,
                children: [
                  for (final badge in items)
                    SizedBox(
                      width: itemWidth,
                      child: Medal(badge: badge),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
