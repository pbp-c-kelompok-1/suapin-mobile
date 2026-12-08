import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'models/food_models.dart';
import 'services/scanner_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CarbonBudgetModel _budget = CarbonBudgetModel.fallback();
  List<FoodLogEntry> _logs = [];
  List<FoodItem> _catalog = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final request = context.read<CookieRequest>();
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

  Future<void> _deleteLog(FoodLogEntry entry) async {
    final request = context.read<CookieRequest>();
    final service = ScannerService(request);

    final success = await service.deleteFoodLog(entry.id);
    if (!mounted) return;

    if (success) {
      setState(() {
        _logs.removeWhere((l) => l.id == entry.id);
        final newUsed = (_budget.usedGrams - entry.co2Grams).clamp(0.0, _budget.budgetGrams * 2);
        final newRem = (_budget.budgetGrams - newUsed).clamp(0.0, _budget.budgetGrams);
        _budget = CarbonBudgetModel(
          date: _budget.date,
          budgetGrams: _budget.budgetGrams,
          usedGrams: newUsed,
          remainingGrams: newRem,
          percentageUsed: _budget.budgetGrams > 0 ? (newUsed / _budget.budgetGrams) : 0,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Log ${entry.foodName} berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      // Local fallback removal
      setState(() {
        _logs.removeWhere((l) => l.id == entry.id);
      });
    }
  }

  void _showScanModal(BuildContext context, String sourceTitle) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _FoodScanDialog(
          sourceTitle: sourceTitle,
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
              messenger.showSnackBar(
                SnackBar(
                  content: Text('$name berhasil dicatat! (+${co2.toInt()}g CO₂)'),
                  backgroundColor: const Color(0xFF16A34A),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              _loadData();
            } else {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(res['message'] ?? 'Gagal menyimpan ke server.'),
                  backgroundColor: Colors.red.shade700,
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
    final progress = (_budget.budgetGrams > 0
            ? (_budget.usedGrams / _budget.budgetGrams)
            : 0.0)
        .clamp(0.0, 1.0);
    final remaining = _budget.remainingGrams;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FoodScan AI & Karbon', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan data',
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero scan banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/memindai.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.photo_camera_outlined,
                            size: 40,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pindai Makanan Anda',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ambil foto atau pilih dari galeri untuk mendeteksi makanan dan menghitung emisi karbonnya secara otomatis.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => _showScanModal(context, 'Kamera'),
                          icon: const Icon(Icons.camera_alt, size: 18),
                          label: const Text('Buka Kamera'),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF16A34A),
                            side: const BorderSide(color: Color(0xFF16A34A)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => _showScanModal(context, 'Galeri'),
                          icon: const Icon(Icons.photo_library_outlined, size: 18),
                          label: const Text('Galeri'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Carbon Budget card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Anggaran Karbon Hari Ini', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          '${_budget.usedGrams.toInt()} / ${_budget.budgetGrams.toInt()} g CO₂',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress > 0.85 ? Colors.red : const Color(0xFF16A34A),
                      ),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      remaining > 0
                          ? 'Sisa kuota: ${remaining.toInt()} g CO₂ (${((1.0 - progress) * 100).toInt()}% tersisa)'
                          : 'Peringatan: Kamu telah melebihi batas anggaran karbon harian!',
                      style: TextStyle(
                        color: remaining > 0 ? Colors.green.shade800 : Colors.red.shade800,
                        fontSize: 12,
                        fontWeight: remaining > 0 ? FontWeight.w500 : FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logs header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Log Makanan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_logs.length} catatan',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF16A34A))),
                )
              else if (_logs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.restaurant_outlined, size: 40, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada catatan makanan hari ini.',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pindai piring makanmu untuk memulai!',
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    final log = _logs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.shade50,
                          child: const Icon(Icons.eco, color: Color(0xFF16A34A)),
                        ),
                        title: Text(log.foodName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${log.scannedAt.hour.toString().padLeft(2, '0')}:${log.scannedAt.minute.toString().padLeft(2, '0')} • ≈ ${log.analogy}',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '+${log.co2Grams.toInt()}g',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: log.co2Grams > 800 ? Colors.red.shade700 : Colors.green.shade700,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                              onPressed: () => _deleteLog(log),
                            ),
                          ],
                        ),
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

class _FoodScanDialog extends StatefulWidget {
  final String sourceTitle;
  final List<FoodItem> catalog;
  final Future<void> Function(String name, double co2, String notes) onFoodLogged;

  const _FoodScanDialog({
    required this.sourceTitle,
    required this.catalog,
    required this.onFoodLogged,
  });

  @override
  State<_FoodScanDialog> createState() => _FoodScanDialogState();
}

class _FoodScanDialogState extends State<_FoodScanDialog> {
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
      co2 = double.tryParse(_customCo2Controller.text.trim()) ?? 450.0;
      if (name.isEmpty) name = 'Makanan Kustom';
    } else if (_selectedItem != null) {
      name = _selectedItem!.name;
      co2 = _selectedItem!.co2PerServingGrams;
    } else {
      name = 'Nasi Goreng Telur';
      co2 = 680.0;
    }

    setState(() => _isSubmitting = true);
    await widget.onFoodLogged(name, co2, 'Dicatat melalui ${widget.sourceTitle}');
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Text(
                'Pindai Makanan (${widget.sourceTitle})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Pilih dari Menu'),
                  selected: !_isCustom,
                  onSelected: (val) => setState(() => _isCustom = !val),
                  selectedColor: const Color(0xFFDCFCE7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Input Kustom'),
                  selected: _isCustom,
                  onSelected: (val) => setState(() => _isCustom = val),
                  selectedColor: const Color(0xFFDCFCE7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_isCustom) ...[
            DropdownButtonFormField<FoodItem>(
              initialValue: _selectedItem,
              decoration: InputDecoration(
                labelText: 'Katalog Makanan Indonesia',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: widget.catalog.map((item) {
                return DropdownMenuItem<FoodItem>(
                  value: item,
                  child: Text('${item.name} (${item.co2PerServingGrams.toInt()}g CO₂)'),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedItem = val),
            ),
          ] else ...[
            TextField(
              controller: _customNameController,
              decoration: InputDecoration(
                labelText: 'Nama Makanan',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customCo2Controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Estimasi Emisi (gram CO₂)',
                hintText: 'Contoh: 500',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFF16A34A)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Estimasi Emisi: ${co2.toInt()} g CO₂\n(Setara berkendara motor $analogy km)',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Catat ke Log Karbon', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
