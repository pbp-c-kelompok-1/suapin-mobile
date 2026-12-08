import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';
import 'package:suapin_mobile/modules/gamification/services/parser.dart';
import 'package:suapin_mobile/modules/gamification/widgets/medal.dart';

/// Halaman koleksi lencana: cari, filter, urutkan, lencana terbuka vs terkunci,
/// dan form tambah/hapus lencana untuk staff. Mengikuti badges.html di versi web.
class BadgesPage extends StatefulWidget {
  final DashboardController c;
  const BadgesPage({super.key, required this.c});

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

  final TextEditingController _search = TextEditingController();

  String _sort = 'rarity-desc';
  String _filter = 'all';
  String _query = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
    final c = widget.c;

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
            IconButton(icon: const Icon(Icons.refresh), onPressed: c.load),
          ],
        ),
        backgroundColor: const Color(0xFFEAF7F1),
        body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            return c.loading
                ? const Center(child: CircularProgressIndicator())
                : _buildContent(badges: c.badges, lockedBadges: c.lockedBadges);
          },
        ),
      ),
    );
  }

  Widget _buildContent({
    required List<BadgeInfo> badges,
    required List<BadgeInfo> lockedBadges,
  }) {
    final total = badges.length + lockedBadges.length;
    final unlocked = _visible(badges, unlocked: true);
    final locked = _visible(lockedBadges, unlocked: false);
    final c = widget.c;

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
                '${badges.length}/$total dimiliki',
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
        const SizedBox(height: 16),
        if (c.profile != null && c.profile!.isStaff)
          _StaffPanel(
            badges: badges,
            c: c,
            onChanged: () async {
              await c.load();
            },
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
                      child: Medal(badge: badge, c: widget.c),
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

class _StaffPanel extends StatefulWidget {
  final DashboardController c;
  final List<BadgeInfo> badges;

  /// Dipanggil setelah tambah/hapus berhasil, supaya daftar dimuat ulang.
  final Future<void> Function() onChanged;

  const _StaffPanel({
    required this.badges,
    required this.c,
    required this.onChanged,
  });

  @override
  State<_StaffPanel> createState() => _StaffPanelState();
}

class _StaffPanelState extends State<_StaffPanel> {
  static const Color _green = Color(0xFF16A34A);
  static const Map<String, String> _criteria = {
    'scan_amount': 'Scan',
    'streak_duration': 'Streak',
  };

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _threshold = TextEditingController();

  String _icon = Parser.iconNames.first;
  String _criteriaType = 'scan_amount';
  bool _submitting = false;
  String? _deleteCode;
  int _resetCount =
      0; // mengganti key dropdown hapus supaya pilihannya ter-reset

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _threshold.dispose();
    super.dispose();
  }

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: error ? Colors.red.shade700 : _green,
        ),
      );
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  );

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await widget.c.postJson(
      data: {
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        'icon': _icon,
        'criteriaType': _criteriaType,
        'threshold': int.parse(_threshold.text.trim()),
      },
    );
    if (!mounted) return;
    _formKey.currentState!.reset();
    _name.clear();
    _description.clear();
    _threshold.clear();
    _submitting = false;
    _snack('Lencana berhasil ditambahkan.');
    await widget.onChanged();
    if (mounted) setState(() => _resetCount++);
  }

  @override
  Widget build(BuildContext context) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kelola lencana',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Khusus Admin',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Tambah lencana',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  maxLength: 100,
                  decoration: _decoration('Nama lencana'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 3,
                  decoration: _decoration('Deskripsi'),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _criteriaType,
                        isExpanded: true,
                        decoration: _decoration('Kriteria'),
                        items: [
                          for (final entry in _criteria.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                        ],
                        onChanged: (value) => setState(
                          () => _criteriaType = value ?? _criteriaType,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _threshold,
                        keyboardType: TextInputType.number,
                        decoration: _decoration('Nilai', hint: 'Contoh: 67'),
                        validator: (value) {
                          final n = int.tryParse((value ?? '').trim());
                          if (n == null || n < 1) return 'Angka tidak valid.';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _icon,
                  isExpanded: true,
                  decoration: _decoration('Ikon'),
                  items: [
                    for (final name in Parser.iconNames)
                      DropdownMenuItem(
                        value: name,
                        child: Row(
                          children: [
                            Icon(Parser.toIcon(name), size: 18),
                            const SizedBox(width: 8),
                            Text(name),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _icon = value ?? _icon),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _submitting ? null : _create,
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.add),
                    label: const Text('Simpan lencana'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
