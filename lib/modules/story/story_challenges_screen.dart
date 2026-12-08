import 'package:material_ui/material_ui.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'models/story_models.dart';
import 'models/story_challenge_models.dart';
import 'services/story_service.dart';

class StoryChallengesScreen extends StatefulWidget {
  const StoryChallengesScreen({super.key});

  @override
  State<StoryChallengesScreen> createState() => _StoryChallengesScreenState();
}

class _StoryChallengesScreenState extends State<StoryChallengesScreen> {
  static const _mint = Color(0xFFE7F5EE);
  static const _teal = Color(0xFF0C7775);
  static const _green = Color(0xFF1DA653);

  late StoryService _service;
  late Future<StoryChallengeCatalog> _future;

  int? _opponentId;
  String _metric = 'lowest_co2';
  int _duration = 7;

  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _service = StoryService(context.read<CookieRequest>());

    _future = _service.fetchChallengeCatalog();
  }

  Future<void> _reload() async {
    final future = _service.fetchChallengeCatalog();

    setState(() => _future = future);

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  Future<void> _perform(Future<String> Function() action) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final message = await action();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

      await _reload();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));

      await _reload();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Widget _card(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCEAE3)),
        boxShadow: [
          BoxShadow(
            color: _teal.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(5, 8),
          ),
          const BoxShadow(
            color: Colors.white,
            blurRadius: 12,
            offset: Offset(-4, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1,
        color: _teal,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF7FAF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCEAE3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCEAE3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _teal, width: 2),
      ),
    );
  }

  Widget _createForm(StoryChallengeCatalog catalog) {
    final selectedOpponent =
        catalog.opponents.any((item) => item.id == _opponentId)
        ? _opponentId
        : null;

    final opponentField = DropdownButtonFormField<int>(
      initialValue: selectedOpponent,
      isExpanded: true,
      decoration: _fieldDecoration('Tantang siapa?'),
      hint: const Text('Pilih lawan'),
      items: catalog.opponents
          .map(
            (item) => DropdownMenuItem<int>(
              value: item.id,
              child: Text(item.username, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: _busy
          ? null
          : (value) {
              setState(() => _opponentId = value);
            },
    );

    final metricField = DropdownButtonFormField<String>(
      initialValue: _metric,
      isExpanded: true,
      decoration: _fieldDecoration('Adu apa?'),
      items: const [
        DropdownMenuItem(
          value: 'lowest_co2',
          child: Text('Emisi CO₂ terendah', overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem(
          value: 'most_scans',
          child: Text(
            'Catatan makanan terbanyak',
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: _busy
          ? null
          : (value) {
              if (value != null) {
                setState(() => _metric = value);
              }
            },
    );

    final durationField = DropdownButtonFormField<int>(
      initialValue: _duration,
      isExpanded: true,
      decoration: _fieldDecoration('Durasi'),
      items: const [
        DropdownMenuItem(value: 3, child: Text('3 hari')),
        DropdownMenuItem(value: 7, child: Text('7 hari')),
      ],
      onChanged: _busy
          ? null
          : (value) {
              if (value != null) {
                setState(() => _duration = value);
              }
            },
    );

    return _card([
      _label('MULAI DARI TANTANGAN KECIL'),

      const SizedBox(height: 12),

      const Text(
        'Buat tantangan',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: Color(0xFF142C25),
        ),
      ),

      const SizedBox(height: 22),

      LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: opponentField),
                const SizedBox(width: 14),
                Expanded(flex: 3, child: metricField),
                const SizedBox(width: 14),
                Expanded(flex: 2, child: durationField),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              opponentField,
              const SizedBox(height: 14),
              metricField,
              const SizedBox(height: 14),
              durationField,
            ],
          );
        },
      ),

      const SizedBox(height: 22),

      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: _green,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: _busy || selectedOpponent == null
            ? null
            : () => _perform(
                () => _service.createChallenge(
                  opponentId: selectedOpponent,
                  metric: _metric,
                  durationDays: _duration,
                  csrfToken: catalog.csrfToken,
                ),
              ),
        icon: const Icon(Icons.send_rounded, size: 18),
        label: Text(
          _busy ? 'Memproses...' : 'Kirim tantangan',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      const SizedBox(height: 18),

      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F9F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: _teal, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Waktu main dimulai setelah penerima '
                'menekan Terima.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF52645C),
                ),
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 12),

      const Text(
        'Satu item tersimpan dihitung sebagai satu '
        'catatan makanan. Emisi memakai total gram CO₂. '
        'Peserta tanpa catatan tidak otomatis menang '
        'melawan peserta yang mencatat makanan.',
        style: TextStyle(fontSize: 12, color: Color(0xFF52645C), height: 1.6),
      ),
    ]);
  }

  Widget _counter(String label, int count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _teal,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _score(String name, DuelScore? score, String metric) {
    final isScan = metric == 'most_scans';

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F9F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(
              score == null
                  ? '—'
                  : isScan
                  ? '${score.count}'
                  : score.co2.toStringAsFixed(1),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              isScan ? 'catatan makanan' : 'gram CO₂',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime date) {
    final local = date.toLocal();
    final formatter = MaterialLocalizations.of(context);

    return '${formatter.formatMediumDate(local)} '
        '${formatter.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)}';
  }

  Widget _duelCard(StoryDuel duel, StoryChallengeCatalog catalog) {
    final pending = duel.status == 'pending';
    final active = duel.status == 'active';
    final finished = duel.status == 'finished';

    final canAccept = pending && duel.opponent == catalog.username;

    final canCancel = pending && duel.challenger == catalog.username;

    final statusLabel = switch (duel.status) {
      'pending' => 'Menunggu',
      'active' => 'Berlangsung',
      'finished' => 'Selesai',
      _ => duel.status,
    };

    final metricLabel = duel.metric == 'most_scans'
        ? 'CATATAN TERBANYAK'
        : 'EMISI TERENDAH';

    return _card([
      Row(
        children: [
          Expanded(child: _label('${duel.durationDays} HARI · $metricLabel')),
          Chip(label: Text(statusLabel)),
        ],
      ),

      const SizedBox(height: 8),

      Text(
        '${duel.challenger} vs ${duel.opponent}',
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
      ),

      const SizedBox(height: 14),

      if (!pending)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _score(duel.challenger, duel.challengerScore, duel.metric),
            const SizedBox(width: 10),
            _score(duel.opponent, duel.opponentScore, duel.metric),
          ],
        ),

      if (duel.startedAt != null) ...[
        const SizedBox(height: 12),
        Text('Mulai: ${_date(duel.startedAt!)}'),
      ],

      if (duel.endsAt != null) ...[
        const SizedBox(height: 4),
        Text('Batas akhir: ${_date(duel.endsAt!)}'),
      ],

      if (duel.error.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(duel.error, style: const TextStyle(color: Colors.redAccent)),
      ],

      if (pending) ...[
        const SizedBox(height: 10),
        Text(
          canAccept
              ? 'Lu menerima undangan tantangan.'
              : 'Menunggu lawan menerima tantangan.',
        ),
      ],

      if (canAccept) ...[
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _green),
          onPressed: _busy
              ? null
              : () => _perform(
                  () => _service.acceptChallenge(duel.id, catalog.csrfToken),
                ),
          child: const Text('Terima tantangan'),
        ),
      ],

      if (canCancel) ...[
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy
              ? null
              : () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Batalkan tantangan?'),
                      content: const Text(
                        'Tantangan yang masih menunggu '
                        'akan dibatalkan.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Kembali'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Batalkan'),
                        ),
                      ],
                    ),
                  );

                  if (!mounted || confirmed != true) return;

                  await _perform(
                    () => _service.cancelChallenge(duel.id, catalog.csrfToken),
                  );
                },
          child: const Text('Batalkan tantangan'),
        ),
      ],

      if (active) ...[
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => _perform(
                  () => _service.refreshChallenge(duel.id, catalog.csrfToken),
                ),
          icon: const Icon(Icons.refresh),
          label: const Text('Perbarui progres'),
        ),
      ],

      if (finished) ...[
        const Divider(height: 28),

        Text(
          duel.winner == null
              ? 'Tantangan berakhir seri.'
              : '${duel.winner} memenangkan tantangan ini.',
          style: const TextStyle(fontWeight: FontWeight.bold, color: _teal),
        ),

        if (duel.finishedAt != null) ...[
          const SizedBox(height: 8),
          Text(
            'Hasil akhir disimpan '
            '${_date(duel.finishedAt!)}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mint,
      appBar: AppBar(
        backgroundColor: _mint,
        title: const Text('Tantangan 1v1'),
        actions: [
          IconButton(
            onPressed: _busy ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<StoryChallengeCatalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people_outline, size: 48, color: _teal),

                    const SizedBox(height: 16),

                    const Text(
                      'Tantangan gagal dimuat',
                      style: TextStyle(fontSize: 20),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      snapshot.error is StoryApiException
                          ? snapshot.error.toString()
                          : 'Respons API belum sesuai.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final catalog = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _reload,
            color: _teal,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Ajak lawanmu mencatat makanan '
                        'dengan lebih sadar selama 3 atau 7 hari.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF52645C),
                        ),
                      ),

                      const SizedBox(height: 24),

                      _createForm(catalog),

                      const SizedBox(height: 8),

                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _counter('Menunggu', catalog.pendingCount),
                            const SizedBox(width: 12),
                            _counter('Berlangsung', catalog.activeCount),
                            const SizedBox(width: 12),
                            _counter('Selesai', catalog.finishedCount),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        'Daftar tantangan',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF142C25),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '${catalog.challenges.length} tantangan',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF52645C),
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (catalog.challenges.isEmpty)
                        _card([
                          const Icon(
                            Icons.people_outline,
                            size: 48,
                            color: _teal,
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Belum ada tantangan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Mulai tantangan pertamamu '
                            'bersama teman!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF52645C)),
                          ),
                        ])
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 760 ? 2 : 1;

                            const gap = 18.0;

                            final duels = catalog.challenges;

                            return Column(
                              children: [
                                for (
                                  int start = 0;
                                  start < duels.length;
                                  start += columns
                                )
                                  IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (
                                          int column = 0;
                                          column < columns;
                                          column++
                                        ) ...[
                                          if (column > 0)
                                            const SizedBox(width: gap),

                                          Expanded(
                                            child: start + column < duels.length
                                                ? _duelCard(
                                                    duels[start + column],
                                                    catalog,
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
