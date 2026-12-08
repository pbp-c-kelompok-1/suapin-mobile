import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/login_prompt.dart';
import '../widgets/social_theme.dart';

/// Tab "Campus War": pilih kampus sendiri + peringkat kampus bulan ini.
///
/// Mengikuti halaman Campus War di web (social/campus_war.html): kartu "Kampusmu" dengan
/// pilihan kampus, lalu daftar peringkat kampus dengan medali emas/perak/perunggu.
class CampusWarTab extends StatefulWidget {
  /// Service API; null = dibuat dari CookieRequest aplikasi (diisi versi palsu saat widget test).
  final SocialService? service;

  const CampusWarTab({super.key, this.service});

  @override
  State<CampusWarTab> createState() => _CampusWarTabState();
}

class _CampusWarTabState extends State<CampusWarTab> {
  late final SocialService _service;
  late Future<CampusWarData> _future;
  List<University> _universities = [];
  int? _selectedUniversity; // pilihan di dropdown (belum tentu sudah disimpan)
  String? _myCampusLabel; // nama kampus yang tampil; diganti dulu sebelum server menjawab
  String? _message;
  bool _messageIsError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SocialService.fromRequest(context.read<CookieRequest>());
    _future = _fetch();
    _loadUniversities();
  }

  Future<CampusWarData> _fetch() async {
    final data = await _service.fetchCampusWar();
    // Kartu "Kampusmu" ada di luar FutureBuilder, jadi perlu setState supaya ikut diperbarui.
    if (mounted) {
      setState(() {
        _myCampusLabel = data.myCampus?.shortName;
        _selectedUniversity ??= data.myCampus?.id;
      });
    }
    return data;
  }

  Future<void> _loadUniversities() async {
    try {
      final list = await _service.fetchUniversities();
      if (mounted) setState(() => _universities = list);
    } on SocialApiException {
      // Daftar kampus gagal dimuat: dropdown kosong, pesan error tampil di bagian peringkat.
    }
  }

  Future<void> _load() async {
    final future = _fetch();
    // Pakai blok { } (bukan =>) supaya closure setState tidak mengembalikan Future,
    // karena Flutter melarang setState menerima fungsi yang mengembalikan Future.
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  /// Event tombol "Pilih/Ganti kampus". Nama kampus langsung berganti (optimistic);
  /// kalau server menolak, tampilan dikembalikan seperti semula.
  Future<void> _saveCampus() async {
    final id = _selectedUniversity;
    if (id == null) {
      setState(() {
        _message = 'Pilih kampus dulu.';
        _messageIsError = true;
      });
      return;
    }
    final previous = _myCampusLabel;
    final picked = _universities.where((u) => u.id == id).firstOrNull;
    setState(() {
      _saving = true;
      _myCampusLabel = picked?.shortName ?? previous;
      _message = null;
    });
    try {
      final result = await _service.chooseCampus(id);
      if (!mounted) return;
      setState(() {
        _message = result.message;
        _messageIsError = !result.ok;
        if (!result.ok) _myCampusLabel = previous;
      });
      if (result.ok) _load();
    } on SocialApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _message = e.message;
        _messageIsError = true;
        _myCampusLabel = previous;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          if (_message != null) MessageBanner(_message!, error: _messageIsError),
          _buildMyCampusCard(),
          NeuCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHead('Peringkat kampus bulan ini', subtitle: 'rata-rata emisi per scan'),
                FutureBuilder<CampusWarData>(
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
                        title: 'Gagal memuat Campus War',
                        message: snapshot.error.toString(),
                        mascot: 'sedih.png',
                        actionLabel: 'Coba lagi',
                        actionIcon: Icons.refresh,
                        onAction: _load,
                      );
                    }
                    final data = snapshot.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Dihitung dari semua scan anggota kampus bulan ini (sejak ${data.periodStart}). '
                          'Makin kecil makin baik. Kampus perlu minimal ${data.minScans} scan untuk masuk peringkat.',
                          style: SocialText.nunito(13, color: SocialColors.text2),
                        ),
                        const SizedBox(height: 14),
                        if (data.results.isEmpty)
                          const EmptyState(title: 'Belum ada data kampus', message: 'Belum ada kampus terdaftar.'),
                        for (final campus in data.results) _campusRow(campus, data),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCampusCard() {
    if (!_service.loggedIn) {
      return NeuCard(
        child: LoginPrompt(
          message: 'Masuk untuk memilih kampusmu dan ikut Campus War.',
          onLoggedIn: () {
            setState(() {});
            _load();
          },
        ),
      );
    }
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.apartment, color: SocialColors.teal500, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: 'Kampusmu: ', style: SocialText.nunito(15)),
                  TextSpan(
                    text: _myCampusLabel ?? 'belum dipilih',
                    style: SocialText.nunito(15, weight: FontWeight.w800),
                  ),
                ])),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Widget input: dropdown kampus (data dari GET /social/api/universities/).
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: SocialColors.bg, borderRadius: BorderRadius.circular(16)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                hint: Text(_universities.isEmpty ? 'Memuat daftar kampus…' : 'Pilih kampus',
                    style: SocialText.nunito(14, color: SocialColors.text2)),
                // value harus ada di daftar items; kalau belum termuat, tampilkan hint dulu.
                value: _universities.any((u) => u.id == _selectedUniversity) ? _selectedUniversity : null,
                items: [
                  for (final uni in _universities)
                    DropdownMenuItem(
                      value: uni.id,
                      child: Text('${uni.shortName} — ${uni.name}',
                          overflow: TextOverflow.ellipsis, style: SocialText.nunito(14)),
                    ),
                ],
                onChanged: _saving ? null : (value) => setState(() => _selectedUniversity = value),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: NeuButton(
              label: _myCampusLabel == null ? 'Pilih kampus' : 'Ganti kampus',
              icon: Icons.check,
              onPressed: _saving ? null : _saveCampus,
            ),
          ),
        ],
      ),
    );
  }

  Widget _campusRow(CampusRank campus, CampusWarData data) {
    final ranked = campus.pos != null;
    return RankRow(
      highlight: data.myCampus?.id == campus.id,
      leading: [PosBadge(campus.pos)],
      title: campus.shortName,
      subtitle: '${campus.name} · ${campus.activeMembers} dari ${campus.memberCount} mahasiswa aktif · '
          '${campus.scans} scan',
      trailing: ranked
          ? ValueLabel(
              '${campus.avgCo2}',
              'g CO₂/scan',
              note: 'total ${campus.totalKg} kg',
              color: SocialColors.status(SocialColors.statusOf(campus.avgCo2!)),
            )
          : Text('butuh ${data.minScans} scan', style: SocialText.nunito(12, color: SocialColors.text2)),
    );
  }
}
