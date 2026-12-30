import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

import '../../core/widgets/tab_visibility.dart';
import 'models/food_models.dart';
import 'services/scanner_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  CarbonBudgetModel _budget = CarbonBudgetModel.fallback();
  List<FoodLogEntry> _logs = [];
  List<FoodItem> _catalog = [];
  bool _isLoading = true;
  bool _isScanning = false;
  int _lastSyncEpoch = -1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final syncEpoch = context.watch<AuthSessionNotifier>().syncEpoch;
    // Halaman yang tidak sedang dilihat sengaja tidak menyentuh
    // _lastSyncEpoch, jadi ia menarik data nanti saat tabnya dibuka,
    // bukan sekarang bersama lima halaman lain yang ikut ter-mount.
    if (!TabVisibility.of(context)) return;
    if (_lastSyncEpoch != -1 && syncEpoch != _lastSyncEpoch) {
      _loadData(silent: true);
    }
    _lastSyncEpoch = syncEpoch;
  }

  Future<void> _loadData({bool silent = false}) async {
    final request = context.read<CookieRequest>();
    if (!request.loggedIn) {
      if (mounted) {
        setState(() {
          _budget = CarbonBudgetModel.fallback();
          _logs = [];
          _isLoading = false;
        });
      }
      return;
    }
    if (!silent) {
      setState(() => _isLoading = true);
    }
    final service = ScannerService(request);

    final results = await Future.wait([
      service.getCarbonBudget(),
      service.getFoodLogs(),
      service.getFoodItems(),
    ]);

    if (mounted) {
      setState(() {
        _budget = results[0] as CarbonBudgetModel;
        _logs = results[1] as List<FoodLogEntry>;
        _catalog = results[2] as List<FoodItem>;
        _isLoading = false;
      });
    }
  }

  Future<void> _pickAndScanImage(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Kamera/Galeri tidak tersedia di perangkat ini: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    final lowerName = picked.name.toLowerCase();
    final mime = lowerName.endsWith('.png') ? 'image/png' : 'image/jpeg';

    await _analyzeImage(bytes, mime);
  }

  Future<void> _analyzeImage(Uint8List bytes, String mime) async {
    final service = ScannerService(context.read<CookieRequest>());
    setState(() => _isScanning = true);
    try {
      final result = await service.scanFoodImage(
        imageBytes: bytes,
        mimeType: mime,
      );
      if (!mounted) return;
      setState(() => _isScanning = false);
      if (result.detectedItems.isEmpty) {
        _showNoFoodDetectedDialog(bytes, mime);
        return;
      }
      _showAiResultSheet(bytes, result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isScanning = false);
      _showScanFailureDialog(bytes, mime, e.toString());
    }
  }

  void _showNoFoodDetectedDialog(Uint8List bytes, String mime) {
    final t = ChScope.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: t.surface,
        title: Text('Makanan belum terdeteksi', style: fredoka(20, t.text)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'AI belum menemukan makanan di foto ini. Pastikan makanan terlihat jelas, lalu coba lagi atau pilih foto lain.',
                style: nunito(14, t.text2),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  bytes,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Pilih foto lain'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _analyzeImage(bytes, mime);
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  void _showScanFailureDialog(Uint8List bytes, String mime, String error) {
    final t = ChScope.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: t.surface,
        title: Text('Analisis belum berhasil', style: fredoka(20, t.text)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Foto tetap tersimpan sementara. Periksa koneksi lalu coba analisis lagi, atau tutup untuk memilih foto lain.',
                style: nunito(14, t.text2),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  bytes,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 10),
              Text(error, style: nunito(12, t.text2)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _analyzeImage(bytes, mime);
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  void _showAiResultSheet(Uint8List imageBytes, ScanAnalysisResult result) {
    final messenger = ScaffoldMessenger.of(context);
    final t = ChScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: t.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return _AiScanResultSheet(
          imageBytes: imageBytes,
          result: result,
          onConfirmSave: (items) async {
            final service = ScannerService(context.read<CookieRequest>());
            final res = await service.saveFoodItems(
              items: items,
              notes: result.notes,
              rawResponse: result.rawResponse,
            );
            if (!mounted) return;
            if (res['status'] != false) {
              chConfetti(context, n: 65);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    res['message']?.toString() ??
                        'Hasil scan berhasil disimpan ke log!',
                  ),
                  backgroundColor: ChC.green500,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              _loadData();
            } else {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    res['message']?.toString() ?? 'Gagal menyimpan ke server.',
                  ),
                  backgroundColor: ChC.danger,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        );
      },
    );
  }

  Future<void> _deleteLog(FoodLogEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    final request = context.read<CookieRequest>();
    final service = ScannerService(request);

    final success = await service.deleteFoodLog(entry.id);
    if (!mounted) return;

    if (success) {
      setState(() {
        _logs.removeWhere((l) => l.id == entry.id);
        final newUsed = (_budget.usedGrams - entry.co2Grams).clamp(
          0.0,
          _budget.budgetGrams * 2,
        );
        final newRem = (_budget.budgetGrams - newUsed).clamp(
          0.0,
          _budget.budgetGrams,
        );
        _budget = CarbonBudgetModel(
          date: _budget.date,
          budgetGrams: _budget.budgetGrams,
          usedGrams: newUsed,
          remainingGrams: newRem,
          percentageUsed: _budget.budgetGrams > 0
              ? (newUsed / _budget.budgetGrams)
              : 0,
        );
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text('Log ${entry.foodName} berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Gagal menghapus log dari server.'),
          backgroundColor: ChC.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _editLog(FoodLogEntry entry) async {
    final t = ChScope.of(context);
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: entry.foodName);
    final co2Controller = TextEditingController(
      text: entry.co2Grams % 1 == 0
          ? entry.co2Grams.toInt().toString()
          : entry.co2Grams.toString(),
    );
    final notesController = TextEditingController(text: entry.notes);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: t.surface,
        title: Text('Edit catatan makanan', style: fredoka(20, t.text)),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    maxLength: 200,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nama makanan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama makanan wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: co2Controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Emisi CO₂ (gram)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final amount = double.tryParse(value?.trim() ?? '');
                      if (amount == null || amount < 1 || amount > 50000) {
                        return 'Isi angka antara 1–50.000 gram.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    maxLength: 2000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Batal', style: TextStyle(color: t.text2)),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (shouldSave == true && mounted) {
      final service = ScannerService(context.read<CookieRequest>());
      final result = await service.updateFoodLog(
        logId: entry.id,
        name: nameController.text.trim(),
        co2Grams: double.parse(co2Controller.text.trim()),
        notes: notesController.text.trim(),
      );
      if (!mounted) return;
      if (result['status'] == true) {
        await _loadData(silent: true);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Gagal memperbarui log makanan.',
          ),
          backgroundColor: result['status'] == true ? ChC.green500 : ChC.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    nameController.dispose();
    co2Controller.dispose();
    notesController.dispose();
  }

  void _showManualModal(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final t = ChScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: t.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return _ManualFoodDialog(
          catalog: _catalog,
          onFoodLogged: (name, co2, notes) async {
            final request = context.read<CookieRequest>();
            final service = ScannerService(request);

            final res = await service.saveFoodLog(
              name: name,
              co2Grams: co2,
              notes: notes,
            );

            if (!mounted) return;

            if (res['status'] != false) {
              chConfetti(this.context, n: 65);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    '$name berhasil dicatat! (+${co2.toInt()}g CO2)',
                  ),
                  backgroundColor: ChC.green500,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              _loadData();
            } else {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(res['message'] ?? 'Gagal menyimpan ke server.'),
                  backgroundColor: ChC.danger,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final isLoggedIn = context.watch<CookieRequest>().loggedIn;
    final budget = isLoggedIn ? _budget : CarbonBudgetModel.fallback();
    final logs = isLoggedIn ? _logs : const <FoodLogEntry>[];
    final progress =
        (budget.budgetGrams > 0 ? (budget.usedGrams / budget.budgetGrams) : 0.0)
            .clamp(0.0, 1.0);
    final remaining = budget.remainingGrams;

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('FoodScan AI & Karbon', style: fredoka(24, t.text)),
        actions: [
          IconButton(
            tooltip: t.isDark ? 'Mode terang' : 'Mode gelap',
            icon: ChIcon(t.isDark ? 'sun' : 'moon', size: 20, color: t.text2),
            onPressed: () => ChScope.ctrl(context).toggle(),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: t.text2),
            tooltip: 'Segarkan data',
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: ChC.teal500,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero scan banner (neumorphic Raise matching web)
              Raise(
                radius: 26,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Mascot(pose: 'memindai', size: 108),
                    const SizedBox(height: 12),
                    Text('Pindai Makanan Anda', style: fredoka(22, t.text)),
                    const SizedBox(height: 6),
                    Text(
                      'Ambil foto atau pilih dari galeri untuk mendeteksi makanan dan menghitung emisi karbonnya secara otomatis.',
                      textAlign: TextAlign.center,
                      style: nunito(13.5, t.text2),
                    ),
                    const SizedBox(height: 18),
                    if (_isScanning) ...[
                      const CircularProgressIndicator(color: ChC.teal500),
                      const SizedBox(height: 10),
                      Text(
                        'Menganalisis foto makanan dengan AI...',
                        style: nunito(13.5, t.text, w: FontWeight.w800),
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: ChunkyButton(
                              label: 'Kamera',
                              kind: ChBtnKind.ok,
                              small: true,
                              icon: 'scan',
                              onPressed: () =>
                                  _pickAndScanImage(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChunkyButton(
                              label: 'Galeri',
                              kind: ChBtnKind.cta,
                              small: true,
                              onPressed: () =>
                                  _pickAndScanImage(ImageSource.gallery),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ChunkyButton(
                          label: 'Pilih Menu / Input Manual',
                          kind: ChBtnKind.ghost,
                          small: true,
                          onPressed: () => _showManualModal(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Carbon Budget card
              Raise(
                radius: 24,
                depth: 5,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final title = Text(
                          'Anggaran Karbon Hari Ini',
                          style: fredoka(17, t.text),
                        );
                        final total = Text(
                          '${budget.usedGrams.toInt()} / ${budget.budgetGrams.toInt()} g CO2',
                          style: nunito(13, t.text2, w: FontWeight.w800),
                        );
                        if (constraints.maxWidth < 390) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [title, const SizedBox(height: 4), total],
                          );
                        }
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [title, total],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: t.bg,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress > 0.85 ? ChC.danger : ChC.green500,
                        ),
                        minHeight: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      remaining > 0
                          ? 'Sisa kuota: ${remaining.toInt()} g CO2 (${((1.0 - progress) * 100).toInt()}% tersisa)'
                          : 'Peringatan: Kamu telah melebihi batas anggaran karbon harian!',
                      style: nunito(
                        12.5,
                        remaining > 0 ? t.greenText : ChC.danger,
                        w: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Logs header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Riwayat Log Makanan', style: fredoka(19, t.text)),
                  Text(
                    '${logs.length} catatan',
                    style: nunito(12.5, t.text2, w: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (!isLoggedIn)
                Raise(
                  radius: 22,
                  depth: 4,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 38,
                          color: ChC.teal600,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Kamu belum masuk akun',
                          style: nunito(14.5, t.text, w: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Silakan masuk akun terlebih dahulu untuk menyimpan dan melihat riwayat makananmu.',
                          textAlign: TextAlign.center,
                          style: nunito(12.5, t.text2),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(color: ChC.teal500),
                  ),
                )
              else if (logs.isEmpty)
                Raise(
                  radius: 22,
                  depth: 4,
                  padding: const EdgeInsets.all(28),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 40,
                          color: t.text2,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada catatan makanan hari ini.',
                          style: nunito(14, t.text, w: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pindai piring makanmu untuk memulai!',
                          style: nunito(12.5, t.text2),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Raise(
                      radius: 20,
                      depth: 4,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: ChC.green50,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              color: ChC.green600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.foodName,
                                  style: nunito(
                                    14.5,
                                    t.text,
                                    w: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${log.scannedAt.hour.toString().padLeft(2, '0')}:${log.scannedAt.minute.toString().padLeft(2, '0')} • ~ ${log.analogy}',
                                  style: nunito(12, t.text2),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '+${log.co2Grams.toInt()}g',
                            style: fredoka(
                              15,
                              log.co2Grams > 800 ? ChC.danger : t.greenText,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit catatan',
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: t.text2,
                            ),
                            onPressed: () => _editLog(log),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: t.text2,
                            ),
                            onPressed: () => _deleteLog(log),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiScanResultSheet extends StatefulWidget {
  final Uint8List imageBytes;
  final ScanAnalysisResult result;
  final Future<void> Function(List<DetectedFoodItem> items) onConfirmSave;

  const _AiScanResultSheet({
    required this.imageBytes,
    required this.result,
    required this.onConfirmSave,
  });

  @override
  State<_AiScanResultSheet> createState() => _AiScanResultSheetState();
}

class _AiScanResultSheetState extends State<_AiScanResultSheet> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final result = widget.result;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (ctx, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Hasil Deteksi AI', style: fredoka(20, t.text)),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: t.text2),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                widget.imageBytes,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 14),
            Raise(
              radius: 18,
              depth: 4,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total: ${result.totalCo2Grams.toInt()} g CO2',
                        style: fredoka(18, t.text),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ChC.green50,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '+${result.xpEarned} XP',
                          style: nunito(12, t.greenText, w: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.statusLabel} • ${result.analogy}',
                    style: nunito(12.5, t.tealText, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('Item Terdeteksi', style: fredoka(16, t.text)),
            const SizedBox(height: 8),
            ...result.detectedItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Raise(
                  radius: 16,
                  depth: 3,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: ChC.green50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.fastfood_outlined,
                          color: ChC.green600,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: nunito(14, t.text, w: FontWeight.w800),
                            ),
                            Text(
                              item.servingDescription.isNotEmpty
                                  ? '${item.servingDescription} • ${item.analogy}'
                                  : item.analogy,
                              style: nunito(12, t.text2),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${item.co2Grams.toInt()}g CO2',
                        style: fredoka(14, t.greenText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (result.alternativeSuggestion.isNotEmpty) ...[
              const SizedBox(height: 8),
              Raise(
                radius: 16,
                depth: 3,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: ChC.warn,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Saran alternatif: ${result.alternativeSuggestion}',
                        style: nunito(12.5, t.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            ChunkyButton(
              label: _saving ? 'Menyimpan...' : 'Simpan ke Log Harian',
              kind: ChBtnKind.ok,
              onPressed: _saving || result.detectedItems.isEmpty
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      await widget.onConfirmSave(result.detectedItems);
                      if (context.mounted) Navigator.pop(context);
                    },
            ),
          ],
        );
      },
    );
  }
}

class _ManualFoodDialog extends StatefulWidget {
  final List<FoodItem> catalog;
  final Future<void> Function(String name, double co2, String notes)
  onFoodLogged;

  const _ManualFoodDialog({required this.catalog, required this.onFoodLogged});

  @override
  State<_ManualFoodDialog> createState() => _ManualFoodDialogState();
}

class _ManualFoodDialogState extends State<_ManualFoodDialog> {
  FoodItem? _selectedItem;
  final _customNameController = TextEditingController();
  final _customCo2Controller = TextEditingController();
  bool _isCustom = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.catalog.isNotEmpty) {
      _selectedItem = widget.catalog.first;
    }
  }

  @override
  void dispose() {
    _customNameController.dispose();
    _customCo2Controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    String name;
    double co2;

    if (_isCustom) {
      name = _customNameController.text.trim();
      final parsedCo2 = double.tryParse(_customCo2Controller.text.trim());
      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nama makanan tidak boleh kosong.'),
            backgroundColor: ChC.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (parsedCo2 == null || parsedCo2 <= 0 || parsedCo2 > 50000) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Estimasi emisi harus antara 1 hingga 50.000 gram CO2.',
            ),
            backgroundColor: ChC.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      co2 = parsedCo2;
    } else if (_selectedItem != null) {
      name = _selectedItem!.name;
      co2 = _selectedItem!.co2PerServingGrams;
    } else {
      name = 'Nasi Goreng Telur';
      co2 = 680.0;
    }

    setState(() => _isSubmitting = true);
    await widget.onFoodLogged(name, co2, 'Dicatat manual dari aplikasi');
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    // Parent refreshes the catalog after a save, so selected FoodItem objects
    // can become stale even when the database row is unchanged. Use stable IDs
    // for dropdown values and collapse accidental duplicate rows from the API.
    final catalogById = <int, FoodItem>{
      for (final item in widget.catalog) item.id: item,
    };
    final co2 = _isCustom
        ? (double.tryParse(_customCo2Controller.text) ?? 0.0)
        : (_selectedItem?.co2PerServingGrams ?? 0.0);
    final analogy = (co2 / 200.0).toStringAsFixed(1);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Catat Makanan', style: fredoka(20, t.text)),
              IconButton(
                icon: Icon(Icons.close_rounded, color: t.text2),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text(
                    'Pilih dari Menu',
                    style: nunito(13, t.text, w: FontWeight.w800),
                  ),
                  selected: !_isCustom,
                  onSelected: (val) => setState(() => _isCustom = !val),
                  selectedColor: ChC.teal100,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text(
                    'Input Kustom',
                    style: nunito(13, t.text, w: FontWeight.w800),
                  ),
                  selected: _isCustom,
                  onSelected: (val) => setState(() => _isCustom = val),
                  selectedColor: ChC.teal100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_isCustom) ...[
            DropdownButtonFormField<int>(
              initialValue: catalogById.containsKey(_selectedItem?.id)
                  ? _selectedItem!.id
                  : catalogById.keys.firstOrNull,
              decoration: InputDecoration(
                labelText: 'Katalog Makanan Indonesia',
                filled: true,
                fillColor: t.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              items: catalogById.values.map((item) {
                return DropdownMenuItem<int>(
                  value: item.id,
                  child: Text(
                    '${item.name} (${item.co2PerServingGrams.toInt()}g CO2)',
                    style: nunito(13.5, t.text),
                  ),
                );
              }).toList(),
              onChanged: (id) => setState(() {
                if (id != null) _selectedItem = catalogById[id];
              }),
            ),
          ] else ...[
            TextField(
              controller: _customNameController,
              decoration: InputDecoration(
                labelText: 'Nama Makanan',
                filled: true,
                fillColor: t.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customCo2Controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Estimasi Emisi (gram CO2)',
                hintText: 'Contoh: 500',
                filled: true,
                fillColor: t.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          Raise(
            radius: 16,
            depth: 3,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: ChC.green600),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Estimasi Emisi: ${co2.toInt()} g CO2\n(Setara berkendara motor $analogy km)',
                    style: nunito(12.5, t.text, w: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ChunkyButton(
            label: _isSubmitting ? 'Menyimpan...' : 'Catat ke Log Karbon',
            kind: ChBtnKind.ok,
            onPressed: _isSubmitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
