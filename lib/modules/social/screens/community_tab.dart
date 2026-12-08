import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/login_prompt.dart';
import '../widgets/map_pin.dart';
import '../widgets/social_theme.dart';
import 'canteen_panel.dart';
import 'share_post_screen.dart';

/// Tab "Community": peta kantin berisi foto makanan dari mahasiswa.
///
/// Sama dengan halaman Community di web (social/community_map.html):
///   - filter waktu (Hari ini / 7 hari / Semua) dan filter fakultas
///   - peta OpenStreetMap dengan pin berwarna sesuai rata-rata CO2 + angka jumlah foto
///   - pencet pin -> panel kantin (ringkasan + galeri foto + "Muat lagi")
///   - tombol "Bagikan" untuk mengunggah foto makanan sendiri
class CommunityTab extends StatefulWidget {
  /// Service API; null = dibuat dari CookieRequest aplikasi (diisi versi palsu saat widget test).
  final SocialService? service;

  const CommunityTab({super.key, this.service});

  @override
  State<CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<CommunityTab> {
  static const _ranges = {'today': 'Hari ini', 'week': '7 hari', 'all': 'Semua'};
  static const _campusCenter = LatLng(-6.3665, 106.8277); // titik awal peta = sama dengan web (UI Depok)

  late final SocialService _service;
  final _mapController = MapController();
  String _range = 'all';
  String _faculty = '';
  List<String> _faculties = [];
  List<CanteenPin> _pins = [];
  bool _loading = true;
  String? _error;
  int? _selectedPin;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SocialService.fromRequest(context.read<CookieRequest>());
    _load();
  }

  /// Ambil pin kantin sesuai filter, lalu geser peta supaya semua pin terlihat.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.fetchCanteens(range: _range, faculty: _faculty);
      if (!mounted) return;
      setState(() {
        _pins = data.canteens;
        _faculties = data.faculties;
        _loading = false;
      });
      _fitPins();
    } on SocialApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _fitPins() {
    if (_pins.isEmpty) return;
    final points = [for (final p in _pins) LatLng(p.lat, p.lng)];
    try {
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(48),
        maxZoom: 18,
      ));
    } catch (_) {
      // Peta belum selesai dibuat (belum punya ukuran); posisi awal tetap di kampus.
    }
  }

  /// Event pencet pin: buka panel kantin di bottom sheet.
  Future<void> _openPanel(CanteenPin pin) async {
    setState(() => _selectedPin = pin.id);
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CanteenPanel(service: _service, canteenId: pin.id, range: _range),
    );
    if (!mounted) return;
    setState(() => _selectedPin = null);
    if (changed == true) _load(); // ada foto yang dihapus -> jumlah di pin berubah
  }

  /// Event tombol "Bagikan": buka form bagikan foto. Tamu diminta login dulu.
  Future<void> _openShare() async {
    if (!_service.loggedIn) {
      final ok = await openLogin(context);
      if (!ok || !mounted) return;
    }
    final shared = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SharePostScreen(service: _service)),
    );
    if (shared == true && mounted) {
      showSocialSnack(context, 'Foto makananmu sudah tampil di peta Community.');
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Peta sengaja TIDAK diletakkan di dalam ListView: kalau di dalam daftar yang bisa digulir,
    // gerakan geser peta akan "direbut" oleh daftar.
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHead('Peta kantin', subtitle: 'foto makanan dari mahasiswa'),
                  // Widget input: filter rentang waktu dan fakultas.
                  PillTabs(
                    options: _ranges,
                    selected: _range,
                    onChanged: (value) {
                      _range = value;
                      _load();
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: SocialColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: raisedShadow,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _faculty,
                              items: [
                                DropdownMenuItem(
                                    value: '', child: Text('Semua fakultas', style: SocialText.nunito(14))),
                                for (final f in _faculties)
                                  DropdownMenuItem(value: f, child: Text(f, style: SocialText.nunito(14))),
                              ],
                              onChanged: (value) {
                                _faculty = value ?? '';
                                _load();
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: 'Muat ulang',
                        onPressed: _loading ? null : _load,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(borderRadius: BorderRadius.circular(22), child: _buildMap()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 76),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Legend(),
                  const SizedBox(height: 6),
                  Text('Pencet pin kantin untuk melihat foto makanannya.',
                      style: SocialText.nunito(12.5, color: SocialColors.text2)),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: NeuButton(
            label: 'Bagikan foto',
            icon: Icons.add_a_photo_outlined,
            kind: NeuButtonKind.ok,
            onPressed: _openShare,
          ),
        ),
      ],
    );
  }

  Widget _buildMap() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _campusCenter,
            initialZoom: 16,
            onMapReady: _fitPins,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'id.suapin.mobile',
              maxZoom: 19,
            ),
            MarkerLayer(
              markers: [
                for (final pin in _pins)
                  Marker(
                    point: LatLng(pin.lat, pin.lng),
                    width: MapPin.width,
                    height: MapPin.height,
                    // Ujung bawah pin tepat di titik kantin (seperti iconAnchor di Leaflet).
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => _openPanel(pin),
                      child: Tooltip(
                        message: '${pin.name} · ${pin.postCount} foto',
                        child: MapPin(count: pin.postCount, status: pin.status, selected: _selectedPin == pin.id),
                      ),
                    ),
                  ),
              ],
            ),
            // Atribusi wajib untuk peta OpenStreetMap.
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: const Color(0xB3FFFFFF),
                child: Text('© OpenStreetMap contributors', style: SocialText.nunito(10, color: SocialColors.text2)),
              ),
            ),
          ],
        ),
        if (_error != null)
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0xE6FFFFFF),
              child: SingleChildScrollView(
                child: EmptyState(
                  title: 'Gagal memuat peta',
                  message: _error!,
                  mascot: 'sedih.png',
                  actionLabel: 'Coba lagi',
                  actionIcon: Icons.refresh,
                  onAction: _load,
                ),
              ),
            ),
          )
        else if (!_loading && _pins.isEmpty)
          Positioned(
            left: 12,
            right: 12,
            top: 12,
            child: MessageBanner('Tidak ada kantin untuk fakultas ini.'),
          ),
        if (_loading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x66FFFFFF),
              child: Center(child: CircularProgressIndicator(color: SocialColors.teal500)),
            ),
          ),
      ],
    );
  }
}

/// Keterangan warna pin, sama dengan legenda di web.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text, style: SocialText.nunito(12, color: SocialColors.text2)),
        ]);
    return Wrap(spacing: 14, runSpacing: 6, children: [
      item(SocialColors.ok, 'Rata-rata ≤ 600 g CO₂'),
      item(SocialColors.warn, '≤ 1.200 g'),
      item(SocialColors.danger, '> 1.200 g'),
      item(SocialColors.text2, 'Belum ada foto'),
    ]);
  }
}
