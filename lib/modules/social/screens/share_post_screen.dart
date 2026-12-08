import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../models/social_models.dart';
import '../services/social_service.dart';
import '../widgets/social_theme.dart';

/// Form "Bagikan ke Community": versi mobile dari kotak "Bagikan ke Community" di halaman
/// hasil scan web (social/partials/share_to_community.html).
///
/// Isian: foto makanan, makanan dari log scan (CO2 dihitung dari sini), lokasi (kantin terdekat
/// dideteksi lewat GPS seperti di web, atau "Lokasi lain…"), nama makanan, dan harga.
/// Mengembalikan true lewat Navigator.pop kalau berhasil dibagikan.
class SharePostScreen extends StatefulWidget {
  final SocialService service;

  const SharePostScreen({super.key, required this.service});

  @override
  State<SharePostScreen> createState() => _SharePostScreenState();
}

class _SharePostScreenState extends State<SharePostScreen> {
  static const _other = 'other';

  final _foodController = TextEditingController();
  final _priceController = TextEditingController();
  final _customController = TextEditingController();

  Uint8List? _photo;
  List<ShareableLog> _logs = [];
  final Set<int> _selectedLogs = {};
  List<CanteenPin> _canteens = [];
  String? _location; // id kantin (teks) atau 'other'
  String _locationStatus = ''; // hasil deteksi lokasi, contoh "Kamu sepertinya di Kancil (12 m)."
  bool _loading = true;
  bool _detecting = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _foodController.dispose();
    _priceController.dispose();
    _customController.dispose();
    super.dispose();
  }

  /// Ambil log scan milik user dan daftar kantin, lalu coba deteksi lokasi (seperti di web).
  Future<void> _loadOptions() async {
    try {
      final results = await Future.wait([
        widget.service.fetchShareableLogs(),
        widget.service.fetchCanteens(),
      ]);
      if (!mounted) return;
      setState(() {
        _logs = results[0] as List<ShareableLog>;
        _canteens = (results[1] as CommunityMapData).canteens;
        _loading = false;
      });
      _detectLocation();
    } on SocialApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  /// Event tombol Kamera / Galeri. Foto langsung dikecilkan (maks 1080 px) supaya ringan dikirim.
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1080, maxHeight: 1080, imageQuality: 82);
      if (file == null) return; // user batal memilih
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        _showError('Foto terlalu besar (maksimal 5 MB).');
        return;
      }
      setState(() {
        _photo = bytes;
        _error = null;
      });
    } catch (_) {
      _showError(source == ImageSource.camera
          ? 'Kamera tidak bisa dibuka. Coba pilih dari galeri.'
          : 'Foto tidak bisa dibuka. Coba pilih foto lain.');
    }
  }

  /// Deteksi kantin terdekat dari GPS. Semua kemungkinan gagal (GPS mati, izin ditolak,
  /// lokasi tidak akurat) dijelaskan ke user, dan user tetap bisa memilih manual.
  Future<void> _detectLocation() async {
    setState(() {
      _detecting = true;
      _locationStatus = 'Mendeteksi lokasi…';
    });
    String status;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        status = 'GPS mati. Pilih kantin secara manual.';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          status = 'Izin lokasi tidak diberikan. Pilih kantin secara manual.';
        } else {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 10),
            ),
          );
          final result = await widget.service.fetchNearest(pos.latitude, pos.longitude, pos.accuracy);
          // Jangan menimpa pilihan yang sudah dibuat user sendiri sebelum deteksi selesai.
          if (_location == null && result.recommended != null && _canteens.any((c) => c.id == result.recommended)) {
            _location = '${result.recommended}';
          }
          status = result.describe();
        }
      }
    } on SocialApiException catch (e) {
      status = '${e.message} Pilih kantin secara manual.';
    } catch (_) {
      status = 'Gagal mendeteksi lokasi. Pilih kantin secara manual.';
    }
    if (!mounted) return;
    setState(() {
      _detecting = false;
      _locationStatus = status;
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
  }

  /// Validasi di aplikasi dulu (pesan cepat), lalu server memvalidasi ulang (sumber kebenaran).
  String? _validate() {
    if (_photo == null) return 'Pilih foto makanannya dulu.';
    if (_selectedLogs.isEmpty) return 'Pilih minimal satu makanan dari log scan kamu.';
    if (_location == null) return 'Pilih lokasi makanmu.';
    if (_location == _other && _customController.text.trim().isEmpty) {
      return 'Tulis nama lokasinya, misal "warung dekat kos".';
    }
    final priceText = _priceController.text.trim();
    if (priceText.isNotEmpty) {
      final price = int.tryParse(priceText);
      if (price == null) return 'Harga harus berupa angka.';
      if (price < 1) return 'Harga minimal Rp1.';
      if (price > 1000000) return 'Harga maksimal Rp1.000.000.';
    }
    return null;
  }

  Future<void> _submit() async {
    final problem = _validate();
    if (problem != null) {
      _showError(problem);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final priceText = _priceController.text.trim();
      final result = await widget.service.sharePost(
        photoBytes: _photo!,
        logIds: _selectedLogs.toList(),
        canteen: _location!,
        customLocation: _location == _other ? _customController.text.trim() : '',
        foodName: _foodController.text.trim(),
        price: priceText.isEmpty ? null : int.parse(priceText),
      );
      if (!mounted) return;
      if (result.ok) {
        Navigator.pop(context, true);
      } else {
        _showError(result.message);
      }
    } on SocialApiException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Nama makanan otomatis dari log yang dipilih (sama dengan web) selama user belum mengetik sendiri.
  void _toggleLog(ShareableLog log, bool selected) {
    final before = _defaultFoodName();
    setState(() {
      selected ? _selectedLogs.add(log.id) : _selectedLogs.remove(log.id);
    });
    if (_foodController.text.trim().isEmpty || _foodController.text == before) {
      _foodController.text = _defaultFoodName();
    }
  }

  String _defaultFoodName() {
    final names = _logs.where((l) => _selectedLogs.contains(l.id)).map((l) => l.name).join(', ');
    return names.length > 100 ? names.substring(0, 100) : names;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SocialColors.bg,
      appBar: AppBar(
        backgroundColor: SocialColors.bg,
        title: Text('Bagikan ke Community', style: SocialText.fredoka(20)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: SocialColors.teal500))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  'Foto, nama makanan, harga, kantin, dan username kamu akan tampil di peta Community. '
                  'Foto bisa kamu hapus kapan saja.',
                  style: SocialText.nunito(13, color: SocialColors.text2),
                ),
                const SizedBox(height: 14),
                if (_error != null) MessageBanner(_error!, error: true),
                _photoCard(),
                _logsCard(),
                _locationCard(),
                _detailCard(),
                NeuButton(
                  label: _submitting ? 'Mengirim…' : 'Bagikan ke Community',
                  icon: Icons.send,
                  kind: NeuButtonKind.ok,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
    );
  }

  Widget _photoCard() {
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHead('Foto makanan'),
          if (_photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(aspectRatio: 1, child: Image.memory(_photo!, fit: BoxFit.cover)),
            )
          else
            Container(
              height: 140,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: SocialColors.bg, borderRadius: BorderRadius.circular(18)),
              child: Text('Belum ada foto', style: SocialText.nunito(14, color: SocialColors.text2)),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            NeuButton(
              label: 'Kamera',
              icon: Icons.photo_camera_outlined,
              onPressed: _submitting ? null : () => _pickPhoto(ImageSource.camera),
            ),
            NeuButton(
              label: 'Galeri',
              icon: Icons.photo_library_outlined,
              kind: NeuButtonKind.ghost,
              onPressed: _submitting ? null : () => _pickPhoto(ImageSource.gallery),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _logsCard() {
    final available = _logs.where((l) => !l.shared).length;
    final total = _logs
        .where((l) => _selectedLogs.contains(l.id))
        .fold<double>(0, (sum, l) => sum + l.co2Grams)
        .round();
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHead('Makanan dari log scan', subtitle: _selectedLogs.isEmpty ? '7 hari terakhir' : 'total $total g CO₂'),
          if (available == 0)
            Text(
              'Belum ada log scan yang bisa dibagikan. Scan makananmu dulu di menu Scan, lalu kembali ke sini.',
              style: SocialText.nunito(13.5, color: SocialColors.text2),
            ),
          for (final log in _logs)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: SocialColors.teal500,
              value: _selectedLogs.contains(log.id),
              // Log yang sudah pernah dibagikan tidak bisa dipilih lagi (server juga menolaknya).
              onChanged: log.shared || _submitting ? null : (v) => _toggleLog(log, v ?? false),
              title: Text(log.name, style: SocialText.nunito(14.5, weight: FontWeight.w800)),
              subtitle: Text(
                '${log.co2Grams.round()} g CO₂ · ${log.timeAgo}${log.shared ? ' · sudah dibagikan' : ''}',
                style: SocialText.nunito(12, color: SocialColors.text2),
              ),
            ),
        ],
      ),
    );
  }

  Widget _locationCard() {
    final faculties = <String, List<CanteenPin>>{};
    for (final c in _canteens) {
      faculties.putIfAbsent(c.faculty, () => []).add(c);
    }
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHead('Lokasi'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: SocialColors.bg, borderRadius: BorderRadius.circular(16)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _location,
                hint: Text('Pilih kantin', style: SocialText.nunito(14, color: SocialColors.text2)),
                items: [
                  for (final entry in faculties.entries)
                    for (final c in entry.value)
                      DropdownMenuItem(
                        value: '${c.id}',
                        child: Text('${c.name} · ${entry.key}', style: SocialText.nunito(14), overflow: TextOverflow.ellipsis),
                      ),
                  DropdownMenuItem(value: _other, child: Text('Lokasi lain…', style: SocialText.nunito(14))),
                ],
                onChanged: _submitting ? null : (value) => setState(() => _location = value),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(_locationStatus, style: SocialText.nunito(12.5, color: SocialColors.text2)),
              ),
              TextButton.icon(
                onPressed: _detecting || _submitting ? null : _detectLocation,
                icon: const Icon(Icons.my_location, size: 18),
                label: const Text('Deteksi lokasi'),
              ),
            ],
          ),
          if (_location == _other) ...[
            const SizedBox(height: 8),
            _field(_customController, 'Nama lokasi', 'Contoh: warung dekat kos', maxLength: 100),
          ],
        ],
      ),
    );
  }

  Widget _detailCard() {
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHead('Detail', subtitle: 'opsional'),
          _field(_foodController, 'Nama makanan', 'Contoh: Nasi ayam', maxLength: 100),
          const SizedBox(height: 12),
          _field(_priceController, 'Harga (Rp)', '15000', number: true),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, String hint, {int? maxLength, bool number = false}) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      enabled: !_submitting,
      style: SocialText.nunito(15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: SocialColors.bg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}
