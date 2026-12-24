import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/story/story_challenges_screen.dart';

import '../models/challenge_models.dart';
import '../services/challenge_controller.dart';
import '../ui/ch_common.dart';
import '../ui/ch_ui.dart';
import '../ui/share_card.dart';
import '../ui/share_sheet.dart';

/// Halaman Laporan: padanan laporan.html + laporan.js di web.
class LaporanView extends StatefulWidget {
  final ChallengeController c;
  final ValueChanged<int>? onOpenTab;
  const LaporanView({super.key, required this.c, this.onOpenTab});

  @override
  State<LaporanView> createState() => _LaporanViewState();
}

class _LaporanViewState extends State<LaporanView> {
  void _go(int tab) {
    if (widget.onOpenTab != null) {
      widget.onOpenTab!(tab);
    } else {
      chToast(context, 'Buka tab di bawah ya.', icon: 'alert');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final c = widget.c;
    final d = c.data!;
    final r = d.report;
    final range = formatRange(
      r?.weekStart ?? d.weeklyRanking?.weekStart ?? '',
      r?.weekEnd ?? d.weeklyRanking?.weekEnd ?? '',
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ChTopBar(title: 'Laporan minggu ini', chips: [
        if (range.isNotEmpty) ChChip(child: Text(range, style: fredoka(15, t.text))),
      ]),
      _WeekCard(d: d, r: r),
      const SizedBox(height: 26),
      _ProjectionCard(r: r),
      if (d.weeklyRanking != null) ...[
        const SizedBox(height: 26),
        _RecapCard(w: d.weeklyRanking!, d: d),
      ],
      const SizedBox(height: 26),
      _RankCard(c: c, onOpenTab: _go),
      if (d.weeklyRanking != null && d.weeklyRanking!.history.isNotEmpty) ...[
        const SizedBox(height: 26),
        _RankHistoryCard(w: d.weeklyRanking!),
      ],
    ]);
  }
}

// =====================================================================
// Kartu 1: total minggu ini + grafik batang + riwayat laporan
// =====================================================================

class _WeekCard extends StatelessWidget {
  final ChallengeData d;
  final ChReport? r;
  const _WeekCard({required this.d, required this.r});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final total = d.weekly.fold<double>(0, (a, b) => a + b.v);
    final dp = r?.deltaPercent;

    Widget delta;
    if (dp != null) {
      final higher = dp > 0;
      final txt = dp == 0
          ? 'Rata-rata emisimu per hari sama dengan minggu lalu.'
          : 'Rata-rata emisimu per hari ${dp.abs()}% ${higher ? 'lebih tinggi' : 'lebih rendah'} dibanding minggu lalu.';
      final col = higher ? ChC.danger : t.greenText;
      delta = _pill(t, col, txt, icon: 'down', flip: higher);
    } else {
      delta = _pill(t, t.text2, 'Belum bisa dibandingkan dengan minggu lalu karena datanya belum ada.');
    }

    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(fmt1(v), style: fredoka(46, t.text, height: 1)),
          ),
          const SizedBox(width: 10),
          Text('kg CO\u2082', style: nunito(16, t.text2, w: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        delta,
        const SizedBox(height: 20),
        if (!d.hasWeekData)
          const EmptyCard(
            flat: true,
            title: 'Belum ada scan minggu ini',
            text: 'Grafik emisimu muncul setelah kamu scan makanan pertama.',
          )
        else ...[
          _BarChart(weekly: d.weekly, cap: d.budgetMaxKg),
          const SizedBox(height: 18),
          Wrap(spacing: 16, runSpacing: 8, children: [
            _legend(t, ChC.green500, 'Di bawah budget'),
            _legend(t, ChC.danger, 'Lewat budget'),
            _legend(t, ChC.blue500, 'Hari terbaik'),
            _legend(t, t.bg, 'Belum ada data', outline: true),
          ]),
          const SizedBox(height: 10),
          Text('Ketuk batang untuk melihat angkanya.', style: nunito(12.5, t.text2, w: FontWeight.w700)),
        ],
        const SizedBox(height: 24),
        _History(r: r?.history),
      ]),
    );
  }

  Widget _pill(ChT t, Color col, String text, {String? icon, bool flip = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: col == ChC.danger ? t.surface : (t.isDark ? ChC.teal500.withValues(alpha: 0.16) : ChC.green50),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Transform.rotate(angle: flip ? 3.14159 : 0, child: ChIcon(icon, size: 18, color: col)),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(text, style: fredoka(14, col))),
        ]),
      );

  Widget _legend(ChT t, Color col, String label, {bool outline = false}) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: col,
            borderRadius: BorderRadius.circular(5),
            border: outline ? Border.all(color: t.shD) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: nunito(13, t.text2, w: FontWeight.w800)),
      ]);
}

class _BarChart extends StatefulWidget {
  final List<ChWeekBar> weekly;
  final double cap;
  const _BarChart({required this.weekly, required this.cap});

  @override
  State<_BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<_BarChart> with TickerProviderStateMixin {
  // Sama dengan laporan.js / laporan.css di web:
  //  - tiap batang tumbuh 900ms dengan cubic-bezier(.2,.9,.3,1.15) (sedikit memantul)
  //  - batang ke-i mulai setelah 80ms + i * 70ms
  //  - tooltip fade + geser 150ms
  static const _baseDelayMs = 80;
  static const _staggerMs = 70;
  static const _growMs = 900;
  static const _tipMs = 150;
  static const _growCurve = Cubic(0.2, 0.9, 0.3, 1.15);

  late final AnimationController _grow = AnimationController(vsync: this);
  late final AnimationController _tipCtl = AnimationController(vsync: this, duration: const Duration(milliseconds: _tipMs));

  int? _tip; // batang yang tooltipnya sedang tampil
  int? _lastTip; // tetap dipakai supaya tooltip bisa fade-out
  Timer? _timer;
  bool _reduce = false;
  bool _started = false;

  int _totalMs(int n) => _baseDelayMs + math.max(0, n - 1) * _staggerMs + _growMs;

  @override
  void initState() {
    super.initState();
    _grow.duration = Duration(milliseconds: _totalMs(widget.weekly.length));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // padanan prefers-reduced-motion di web
    _reduce = MediaQuery.of(context).disableAnimations;
    _tipCtl.duration = _reduce ? Duration.zero : const Duration(milliseconds: _tipMs);
    if (!_started) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(covariant _BarChart old) {
    super.didUpdateWidget(old);
    if (!_sameData(old.weekly, widget.weekly) || old.cap != widget.cap) {
      _grow.duration = Duration(milliseconds: _totalMs(widget.weekly.length));
      _play(); // data berubah (mis. setelah tarik-untuk-muat-ulang): batang tumbuh lagi
    }
  }

  bool _sameData(List<ChWeekBar> a, List<ChWeekBar> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].v != b[i].v || a[i].hasData != b[i].hasData || a[i].future != b[i].future) return false;
    }
    return true;
  }

  void _play() {
    if (_reduce) {
      _grow.value = 1;
    } else {
      _grow.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _grow.dispose();
    _tipCtl.dispose();
    super.dispose();
  }

  void _show(int i) {
    _timer?.cancel();
    final changed = _lastTip != i;
    setState(() {
      _tip = i;
      _lastTip = i;
    });
    _tipCtl.forward(from: changed ? 0.0 : null);
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) _hideNow();
    });
  }

  void _hide(int i) {
    if (_tip == i) _hideNow();
  }

  void _hideNow() {
    _tip = null;
    _tipCtl.reverse();
  }

  /// Progres tumbuh batang ke-[i] (0 -> ~1, boleh sedikit melewati 1 karena memantul).
  double _progress(int i) {
    final start = (_baseDelayMs + i * _staggerMs) / _totalMs(widget.weekly.length);
    return Interval(start, 1.0, curve: _growCurve).transform(_grow.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final weekly = widget.weekly;
    final cap = widget.cap;
    final withData = weekly.where((w) => w.hasData).toList();
    final best = withData.isEmpty ? 0.0 : withData.map((w) => w.v).reduce((a, b) => a < b ? a : b);
    final maxV = [cap, ...weekly.map((w) => w.v), 0.1].reduce((a, b) => a > b ? a : b) * 1.2;
    const chartH = 210.0;
    const labelH = 30.0;
    const area = chartH - labelH;
    const gap = 8.0;

    double pillarH(ChWeekBar w) =>
        w.hasData ? (w.v / maxV * area * 0.92).clamp(6.0, area).toDouble() : area * 0.04 + 6;

    String tipText(ChWeekBar w) =>
        w.hasData ? '${fmt1(w.v)} kg' : (w.future ? 'Belum tiba' : 'Belum ada data');

    return SizedBox(
      height: chartH + 40,
      child: LayoutBuilder(builder: (context, cons) {
        final width = cons.maxWidth;
        final n = weekly.length;
        final colW = (width - gap * (n - 1)) / n;

        Widget? bubble;
        final tipIdx = _lastTip;
        if (tipIdx != null && tipIdx < n) {
          final w = weekly[tipIdx];
          final msg = tipText(w);
          final est = msg.length * 7.4 + 24;
          final center = tipIdx * (colW + gap) + colW / 2;
          final left = (center - est / 2).clamp(0.0, math.max(0.0, width - est)).toDouble();
          bubble = Positioned(
            left: left,
            bottom: 26 + pillarH(w) + 10,
            child: IgnorePointer(
              child: FadeTransition(
                opacity: _tipCtl,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(_tipCtl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(10)),
                    child: Text(msg, style: fredoka(13, t.bg)),
                  ),
                ),
              ),
            ),
          );
        }

        return Stack(clipBehavior: Clip.none, children: [
          // garis budget putus-putus
          Positioned(
            left: 0,
            right: 0,
            bottom: labelH + (cap / maxV * area * 0.92),
            child: Stack(clipBehavior: Clip.none, children: [
              CustomPaint(size: const Size(double.infinity, 3), painter: _DashPainter(ChC.warn.withValues(alpha: 0.75))),
              Positioned(
                right: 0,
                top: -24,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(8)),
                  child: Text('Budget ${fmt1(cap)}', style: nunito(12, const Color(0xFFB87400), w: FontWeight.w800)),
                ),
              ),
            ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: chartH,
            child: AnimatedBuilder(
              animation: _grow,
              builder: (context, _) => Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  Expanded(
                    child: MouseRegion(
                      onEnter: (_) => _show(i),
                      onExit: (_) => _hide(i),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _show(i),
                        child: _col(t, weekly[i], best, cap, pillarH(weekly[i]) * _progress(i)),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
          ?bubble,
        ]);
      }),
    );
  }

  Widget _col(ChT t, ChWeekBar w, double best, double cap, double h) {
    final over = w.hasData && w.v > cap;
    final isBest = w.hasData && !over && w.v == best;
    const radius = BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.circular(12));

    BoxDecoration deco;
    if (over) {
      deco = const BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFF7A7A), ChC.danger]),
        boxShadow: [BoxShadow(color: Color(0xFFA82D2D), offset: Offset(0, 4))],
      );
    } else if (isBest) {
      deco = const BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ChC.blue400, ChC.blue600]),
        boxShadow: [BoxShadow(color: ChC.blue800, offset: Offset(0, 4))],
      );
    } else {
      deco = const BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ChC.green400, ChC.green600]),
        boxShadow: [BoxShadow(color: ChC.green800, offset: Offset(0, 4))],
      );
    }

    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      SizedBox(
        width: 44,
        height: math.max(0.0, h),
        child: w.hasData
            ? DecoratedBox(decoration: deco)
            : Opacity(opacity: w.future ? 0.45 : 1, child: const InsetBox(radius: 12, depth: 3, blur: 6)),
      ),
      const SizedBox(height: 8),
      Text(w.d, style: nunito(13, w.today ? t.cta : t.text2, w: FontWeight.w800)),
    ]);
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  _DashPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 1.5), Offset(x + 7, 1.5), p);
      x += 12;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

// ---------- riwayat laporan mingguan ----------

class _History extends StatelessWidget {
  final ChHistory? r;
  const _History({required this.r});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final h = r;
    final small = nunito(13.6, t.text2, w: FontWeight.w700, height: 1.45);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Laporan minggu-minggu sebelumnya', style: fredoka(18.4, t.text)),
      const SizedBox(height: 6),
      if (h == null || h.weeks.isEmpty)
        Text('Belum ada laporan sebelumnya. Rekap mingguan akan tersimpan otomatis setelah minggu ini selesai.', style: small)
      else ...[
        if (h.weeks.any((w) => w.hasData)) ...[
          Text('Ketuk "Lihat rincian minggu ini" untuk membuka ringkasan tiap minggu.', style: small),
        ],
        const SizedBox(height: 12),
        for (final w in h.weeks) Padding(padding: const EdgeInsets.only(bottom: 10), child: _WeekItem(w: w)),
        const SizedBox(height: 2),
        Text(
          'Dicatat sejak akunmu dibuat (${formatDateLong(h.joined)}) dan disimpan sampai sekitar 6 bulan terakhir.',
          style: small,
        ),
      ],
    ]);
  }
}

class _WeekItem extends StatefulWidget {
  final ChHistWeek w;
  const _WeekItem({required this.w});

  @override
  State<_WeekItem> createState() => _WeekItemState();
}

class _WeekItemState extends State<_WeekItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final w = widget.w;
    final dp = w.deltaPercent;
    String? chip;
    Color chipCol = t.text2;
    if (dp != null) {
      if (dp > 0) {
        chip = 'Rata-rata harian ${w.deltaAbs ?? dp.abs()}% lebih tinggi dari minggu sebelumnya';
        chipCol = ChC.danger;
      } else if (dp < 0) {
        chip = 'Rata-rata harian ${w.deltaAbs ?? dp.abs()}% lebih rendah dari minggu sebelumnya';
        chipCol = t.greenText;
      } else {
        chip = 'Rata-rata harian sama dari minggu sebelumnya';
      }
    }

    return InsetBox(
      radius: 16,
      depth: 3,
      blur: 7,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(formatRange(w.start, w.end), style: fredoka(15, t.text))),
          if (w.hasData) Text('${fmt1(w.totalKg)} kg CO\u2082', style: nunito(14.4, t.text, w: FontWeight.w800)),
        ]),
        if (!w.hasData)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Belum ada scan di minggu ini. Yuk mulai lagi, setiap scan membantu memantau jejak karbonmu.',
              style: nunito(13.6, t.text2, w: FontWeight.w700, height: 1.45),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 8,
                color: t.surface,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (w.bar / 100).clamp(0.0, 1.0).toDouble(),
                  child: Container(color: ChC.green500),
                ),
              ),
            ),
          ),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(
              '${w.daysLogged} hari scan \u00b7 ${w.scans} scan${w.overDays > 0 ? ' \u00b7 ${w.overDays} hari lewat budget' : ''}',
              style: nunito(12.8, t.text2, w: FontWeight.w700),
            ),
            if (chip != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(99)),
                child: Text(chip, style: nunito(12.2, chipCol, w: FontWeight.w700)),
              ),
          ]),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(_open ? Icons.arrow_drop_down_rounded : Icons.arrow_right_rounded, size: 22, color: t.cta),
                Text('Lihat rincian minggu ini', style: nunito(14, t.cta, w: FontWeight.w800)),
              ]),
            ),
          ),
          if (_open)
            for (final day in w.days)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _dayRow(t, day),
              ),
        ],
      ]),
    );
  }

  Widget _dayRow(ChT t, ChHistDay day) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 4,
          child: Text(formatDayShort(day.date), style: nunito(13.6, day.hasData ? t.text : t.text2, w: FontWeight.w800)),
        ),
        Expanded(
          flex: 6,
          child: day.hasData
              ? Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${fmt2(day.totalKg)} kg CO\u2082',
                      style: nunito(13.6, day.overBudget ? ChC.danger : t.text, w: FontWeight.w800)),
                  Text(
                    '${day.scans} scan \u00b7 budget ${fmt1(day.budgetKg)} kg${day.overBudget ? ' \u00b7 lewat budget' : ''}',
                    textAlign: TextAlign.right,
                    style: nunito(11.5, t.text2, w: FontWeight.w700),
                  ),
                ])
              : Text('Tidak ada scan', textAlign: TextAlign.right, style: nunito(12, t.text2, w: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// =====================================================================
// Kartu 2: proyeksi setahun
// =====================================================================

class _ProjectionCard extends StatelessWidget {
  final ChReport? r;
  const _ProjectionCard({required this.r});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final p = r?.projection;
    final h = r?.history;
    final body = nunito(14.7, t.text2, w: FontWeight.w700, height: 1.5);

    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Proyeksi setahun', style: fredoka(18.4, t.text)),
        const SizedBox(height: 6),
        Text('Kalau pola makanmu tetap seperti sekarang, ini perkiraan emisi CO\u2082-mu selama setahun.',
            style: nunito(15.2, t.text2, w: FontWeight.w700, height: 1.45)),
        const SizedBox(height: 14),
        if (p == null) ...[
          _big(t, '\u2013', 'kg CO\u2082 per tahun'),
          const SizedBox(height: 12),
          Text('Scan makanan minggu ini untuk melihat perkiraan emisi tahunanmu.', style: body),
        ] else ...[
          _big(t, '${p.kg}', 'kg CO\u2082 per tahun'),
          const SizedBox(height: 12),
          Text.rich(TextSpan(style: body, children: [
            const TextSpan(text: 'Berdasarkan rata-rata '),
            TextSpan(text: '${fmt1(p.dailyAvgKg)} kg CO\u2082 per hari', style: nunito(14.7, t.text, w: FontWeight.w800)),
            TextSpan(text: ', dari ${p.daysLogged} hari yang kamu scan.'),
          ])),
          const SizedBox(height: 18),
          _compareRow(t, 'Proyeksimu', p.barMine, '${p.kg} kg',
              p.isOver ? const [Color(0xFFFF7A7A), ChC.danger] : const [ChC.green400, ChC.green600]),
          const SizedBox(height: 12),
          _compareRow(t, 'Budget setahun', p.barBudget, '${p.budgetYearKg} kg', const [Color(0xFFFFC24D), ChC.warn]),
          const SizedBox(height: 12),
          Text('Budget tahunanmu setara dengan ${p.budgetYearKg} kg CO\u2082.', style: nunito(12.5, t.text2, w: FontWeight.w700)),
          const SizedBox(height: 16),
          _verdict(t, p),
          if (r?.savingsKg != null && r!.savingsKg! > 0) ...[
            const SizedBox(height: 16),
            _save(t, r!),
          ],
          if (p.lowConfidence) ...[
            const SizedBox(height: 14),
            Text('Perkiraan masih awal karena baru ${p.daysLogged} hari yang kamu scan. Tambah data scan agar hasilnya makin akurat.',
                style: nunito(13, t.text2, w: FontWeight.w700, height: 1.45)),
          ],
        ],
        if (h != null && h.projectionKg != null && h.weeksWithData >= 2) ...[
          const SizedBox(height: 18),
          Text('Dari riwayat laporanmu', style: nunito(15, t.text, w: FontWeight.w800)),
          const SizedBox(height: 4),
          Text.rich(TextSpan(style: body, children: [
            TextSpan(text: 'Dari ${h.weeksWithData} minggu yang tercatat, rata-rata emisimu '),
            TextSpan(text: '${fmt1(h.avgDayKg ?? 0)} kg', style: nunito(14.7, t.text, w: FontWeight.w800)),
            const TextSpan(text: ' per hari. Kalau pola itu berlanjut, perkiraannya sekitar '),
            TextSpan(text: '${h.projectionKg} kg', style: nunito(14.7, t.text, w: FontWeight.w800)),
            const TextSpan(text: ' per tahun.'),
          ])),
          if (h.best != null) ...[
            const SizedBox(height: 6),
            Text('Minggu terbaikmu: ${formatRange(h.best!.start, h.best!.end)}, rata-rata ${fmt1(h.best!.avgDayKg)} kg per hari.', style: body),
          ],
        ],
      ]),
    );
  }

  Widget _big(ChT t, String v, String unit) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(v, style: fredoka(41.6, t.text, height: 1)),
          const SizedBox(width: 10),
          Flexible(child: Text(unit, style: nunito(16, t.text2, w: FontWeight.w800))),
        ],
      );

  Widget _compareRow(ChT t, String label, int pct, String val, List<Color> colors) => Row(children: [
        SizedBox(width: 96, child: Text(label, style: nunito(13, t.text2, w: FontWeight.w800))),
        Expanded(
          child: InsetBox(
            height: 16,
            padding: const EdgeInsets.all(3),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _GrowFill(target: (pct / 100).clamp(0.02, 1.0).toDouble(), colors: colors),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(width: 62, child: Text(val, textAlign: TextAlign.right, style: fredoka(14.7, t.text))),
      ]);

  Widget _verdict(ChT t, ChProjection p) {
    final over = p.isOver;
    final bg = over ? const Color(0xFFFFF4DD) : (t.isDark ? ChC.teal500.withValues(alpha: 0.16) : ChC.green50);
    final fg = over ? const Color(0xFF7A4E00) : (t.isDark ? ChC.green300 : ChC.green800);
    final bold = nunito(14.4, fg, w: FontWeight.w800, height: 1.45);
    final norm = nunito(14.4, fg, w: FontWeight.w700, height: 1.45);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        if (!over) ...[ChIcon('leaf', size: 24, color: t.ok), const SizedBox(width: 10)],
        Expanded(
          child: Text.rich(TextSpan(style: norm, children: over
              ? [
                  TextSpan(text: 'Jika pola ini berlanjut, emisi tahunanmu diperkirakan ${p.gapKg} kg CO\u2082 (${p.gapPercent}%) '),
                  TextSpan(text: 'di atas budget', style: bold),
                  const TextSpan(text: '. Coba pilih makanan yang lebih rendah karbon, ya!'),
                ]
              : [
                  TextSpan(text: 'Kabar baik! Emisi tahunanmu diperkirakan ${p.gapKg} kg CO\u2082 (${p.gapPercent}%) '),
                  TextSpan(text: 'di bawah budget', style: bold),
                  const TextSpan(text: '. Pertahankan, ya!'),
                ])),
        ),
      ]),
    );
  }

  Widget _save(ChT t, ChReport r) {
    final saving = r.isSaving == true;
    final trees = (r.savingsTrees ?? 0) > 0 ? ' (setara serapan sekitar ${r.savingsTrees} pohon dalam setahun)' : '';
    final text = saving
        ? 'Dibanding minggu lalu, kalau ritme ini kamu pertahankan selama setahun, kamu bisa menghemat sekitar ${r.savingsKg} kg CO\u2082$trees.'
        : 'Dibanding minggu lalu, kalau ritme ini berlanjut selama setahun, emisimu bertambah sekitar ${r.savingsKg} kg CO\u2082.';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        if (saving) ...[ChIcon('leaf', size: 28, color: t.ok), const SizedBox(width: 12)],
        Expanded(child: Text(text, style: nunito(14, t.text, w: FontWeight.w700, height: 1.45))),
      ]),
    );
  }
}

/// Bar proyeksi: lebar tumbuh dari 0 setelah jeda 150ms, 700ms,
/// cubic-bezier(.2,.9,.3,1.1) (padanan `.pc-fill` + animateReport() di web).
class _GrowFill extends StatefulWidget {
  final double target;
  final List<Color> colors;
  const _GrowFill({required this.target, required this.colors});

  @override
  State<_GrowFill> createState() => _GrowFillState();
}

class _GrowFillState extends State<_GrowFill> {
  static const _curve = Cubic(0.2, 0.9, 0.3, 1.1);
  bool _go = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _go = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: (_go || reduce) ? widget.target : 0),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 700),
      curve: _curve,
      builder: (_, v, _) => FractionallySizedBox(
        // melewati 1.0 sedikit saat memantul; dijepit supaya tidak keluar dari track
        widthFactor: v.clamp(0.0, 1.0).toDouble(),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: LinearGradient(colors: widget.colors),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Rekap peringkat minggu berjalan
// =====================================================================

class _RecapCard extends StatelessWidget {
  final ChWeeklyRanking w;
  final ChallengeData d;
  const _RecapCard({required this.w, required this.d});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final ranked = w.position != null;
    final campus = (w.hasCampus && w.campusPosition != null) ? ' \u00b7 Kampus #${w.campusPosition} dari ${w.campusTotal}' : '';
    final sub = ranked
        ? 'dari ${w.totalUsers} pengguna minggu ini$campus'
        : 'Scanmu minggu ini: ${w.scans}. Minimal ${w.minScans} scan untuk masuk peringkat.';

    Color msgBg = t.bg, msgFg = t.text;
    if (w.tone == 'top') {
      msgBg = t.isDark ? ChC.green500.withValues(alpha: 0.16) : ChC.green50;
      msgFg = t.isDark ? ChC.green300 : ChC.green800;
    } else if (w.tone == 'good') {
      msgBg = t.isDark ? ChC.teal500.withValues(alpha: 0.16) : ChC.teal50;
      msgFg = t.isDark ? ChC.teal300 : ChC.teal800;
    } else if (w.tone == 'push') {
      msgBg = const Color(0xFFFFF4DD);
      msgFg = const Color(0xFF7A4E00);
    }

    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 10, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, alignment: WrapAlignment.spaceBetween, children: [
          Text('Minggu ${formatRange(w.weekStart, w.weekEnd)}', style: fredoka(15, t.text2)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: t.isDark ? ChC.teal500.withValues(alpha: 0.16) : ChC.teal50,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text('Minggu berjalan', style: nunito(12.5, t.isDark ? ChC.teal300 : ChC.teal700, w: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(ranked ? 'Kamu peringkat ke-${w.position}!' : 'Kamu belum masuk peringkat', style: fredoka(25.6, t.text, height: 1.15)),
        const SizedBox(height: 2),
        Text(sub, style: nunito(15, t.text2, w: FontWeight.w700)),
        const SizedBox(height: 12),
        if (w.message.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: msgBg, borderRadius: BorderRadius.circular(18)),
            child: Text(w.message, style: nunito(15, msgFg, w: FontWeight.w700, height: 1.45)),
          ),
        if (w.liveNotice.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ChIcon('trophy', size: 22, color: ChC.warn),
              const SizedBox(width: 10),
              Expanded(child: Text(w.liveNotice, style: nunito(14, t.text, w: FontWeight.w700, height: 1.4))),
            ]),
          ),
        ],
        if (w.top.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Tiga teratas minggu ini', style: fredoka(15.2, t.text2)),
          const SizedBox(height: 10),
          for (final r in w.top) Padding(padding: const EdgeInsets.only(bottom: 12), child: _RankRow(r: r, myAvatar: d.user.avatar)),
        ],
      ]),
    );
  }
}

class _RankRow extends StatelessWidget {
  final ChRankRow r;
  final int myAvatar;
  const _RankRow({required this.r, required this.myAvatar});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    Color posCol = t.bg;
    Color posFg = t.text2;
    if (r.pos == 1) {
      posCol = const Color(0xFFFFC24D);
      posFg = Colors.white;
    } else if (r.pos == 2) {
      posCol = const Color(0xFFB8C4C2);
      posFg = Colors.white;
    } else if (r.pos == 3) {
      posCol = const Color(0xFFD99A6C);
      posFg = Colors.white;
    }
    return Container(
      decoration: r.isMe
          ? BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: ChC.teal300, width: 3))
          : null,
      child: Raise(
        depth: 5,
        radius: 20,
        gradient: r.isMe ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [t.isDark ? ChC.teal500.withValues(alpha: 0.2) : ChC.teal50, t.surface]) : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: posCol, shape: BoxShape.circle),
            child: Text('${r.pos}', style: fredoka(14, posFg)),
          ),
          const SizedBox(width: 12),
          ChAvatar(r.isMe ? myAvatar : r.avatar, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.isMe ? 'Kamu' : r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(15, t.text, w: FontWeight.w800)),
              Text('${r.scans} scan \u00b7 total ${fmt1(r.kg)} kg', style: nunito(12.5, t.text2, w: FontWeight.w700)),
            ]),
          ),
          const SizedBox(width: 8),
          Text.rich(TextSpan(children: [
            TextSpan(text: numId(r.avg), style: fredoka(15, t.text)),
            TextSpan(text: ' g/scan', style: nunito(12, t.text2, w: FontWeight.w700)),
          ])),
        ]),
      ),
    );
  }
}

// =====================================================================
// Peringkat mingguan (tab Teman / Kampus / Nasional)
// =====================================================================

class _RankCard extends StatelessWidget {
  final ChallengeController c;
  final ValueChanged<int> onOpenTab;
  const _RankCard({required this.c, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final d = c.data!;
    final tab = d.rank[c.rankTab]!;
    final minScans = d.weeklyRanking?.minScans ?? 3;

    Widget body;
    if (tab.empty != null) {
      body = _empty(tab, minScans);
    } else {
      final rows = <Widget>[];
      for (var i = 0; i < tab.items.length; i++) {
        final r = tab.items[i];
        if (r.isMe && i > 0 && r.pos > tab.items[i - 1].pos + 1) {
          rows.add(Center(child: Text('\u22ef', style: nunito(16, t.text2, w: FontWeight.w800))));
        }
        rows.add(_RankRow(r: r, myAvatar: d.user.avatar));
      }
      body = Column(children: [for (final w in rows) Padding(padding: const EdgeInsets.only(bottom: 12), child: w)]);
    }

    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Peringkat keseluruhan', style: fredoka(21.6, t.text)),
        const SizedBox(height: 4),
        Text('Sama dengan leaderboard Social. Diurutkan dari rata-rata emisi per scan paling rendah; minimal $minScans scan total.',
            style: nunito(14.4, t.text2, w: FontWeight.w700)),
        const SizedBox(height: 14),
        InsetBox(
          padding: const EdgeInsets.all(5),
          child: Row(children: [
            for (final k in const [('teman', 'Teman'), ('kampus', 'Kampus'), ('nasional', 'Nasional')])
              Expanded(
                child: GestureDetector(
                  onTap: () => c.setRankTab(k.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: c.rankTab == k.$1 ? t.cta : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: c.rankTab == k.$1
                          ? [BoxShadow(color: t.ctaEdge, offset: const Offset(0, 3)), BoxShadow(color: t.ctaGlow, offset: const Offset(0, 8), blurRadius: 14)]
                          : null,
                    ),
                    child: Center(child: Text(k.$2, style: fredoka(15, c.rankTab == k.$1 ? Colors.white : t.text2))),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        body,
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 12, children: [
          ChunkyButton(
            label: 'Bagikan ke Story',
            icon: 'share',
            onPressed: () => openShareSheet(context, _shareData(d)),
          ),
          ChunkyButton(
            label: 'Tantang teman',
            icon: 'sword',
            kind: ChBtnKind.ghost,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoryChallengesScreen()),
              );
            },
          ),
          ChunkyButton(label: 'Leaderboard Social', icon: 'trophy', kind: ChBtnKind.ghost, onPressed: () => onOpenTab(2)),
        ]),
      ]),
    );
  }

  ShareCardData _shareData(ChallengeData d) {
    final w = d.weeklyRanking;
    return ShareCardData(
      name: d.user.name,
      range: w == null ? '' : formatRange(w.weekStart, w.weekEnd),
      position: w?.position,
      total: w?.totalUsers ?? 0,
      campusPosition: w?.campusPosition,
      campusTotal: w?.campusTotal ?? 0,
      kg: d.weekly.fold<double>(0, (a, b) => a + b.v),
      scans: w?.scans ?? 0,
      avg: w?.avg ?? 0,
      weekly: d.weekly,
      cap: d.budgetMaxKg,
    );
  }

  Widget _empty(ChRankTab tab, int minScans) {
    String title, text;
    List<Widget> actions;
    switch (tab.empty) {
      case 'no_friends':
        title = 'Kamu belum punya teman';
        text = 'Tambah teman untuk adu emisi tiap minggu.';
        actions = [ChunkyButton(label: 'Cari teman', icon: 'userplus', kind: ChBtnKind.ok, onPressed: () => onOpenTab(2))];
        break;
      case 'no_campus':
        title = 'Kamu belum memilih kampus';
        text = 'Pilih kampusmu untuk melihat peringkat teman satu kampus.';
        actions = [ChunkyButton(label: 'Pilih kampus', icon: 'building', kind: ChBtnKind.ok, onPressed: () => onOpenTab(2))];
        break;
      case 'no_scan':
        title = 'Kamu belum pernah scan';
        text = 'Scan makanan dulu untuk melihat posisimu di peringkat.';
        actions = [ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => onOpenTab(1))];
        break;
      case 'no_scan_week':
        title = 'Belum ada scan minggu ini';
        text = 'Scan makananmu minggu ini supaya kamu masuk peringkat.';
        actions = [ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => onOpenTab(1))];
        break;
      case 'few_scans':
        title = 'Scan ${tab.need} makanan lagi';
        text = 'Peringkat dihitung dari minimal $minScans scan total. Sedikit lagi kamu masuk!';
        actions = [ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => onOpenTab(1))];
        break;
      default:
        title = 'Belum ada peringkat';
        text = 'Belum ada yang masuk peringkat minggu ini. Jadilah yang pertama!';
        actions = [ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => onOpenTab(1))];
    }
    return EmptyCard(flat: true, title: title, text: text, actions: actions);
  }
}

class _RankHistoryCard extends StatelessWidget {
  final ChWeeklyRanking w;
  const _RankHistoryCard({required this.w});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Riwayat peringkat', style: fredoka(21.6, t.text)),
        const SizedBox(height: 4),
        Text('Riwayat ${w.historyWeeks} minggu terakhir (sekitar 4 bulan), lengkap dengan tanggalnya.',
            style: nunito(14.4, t.text2, w: FontWeight.w700)),
        const SizedBox(height: 14),
        for (final h in w.history) Padding(padding: const EdgeInsets.only(bottom: 10), child: _row(t, h)),
      ]),
    );
  }

  Widget _row(ChT t, ChRankHist h) {
    Widget main;
    String sub = '';
    if (h.status == 'ranked') {
      main = Text.rich(TextSpan(children: [
        TextSpan(text: '#${h.position}', style: fredoka(15, (h.position ?? 9) <= 3 ? ChC.warn : t.text)),
        TextSpan(text: ' dari ${h.total}', style: nunito(14.4, t.text, w: FontWeight.w800)),
      ]));
      sub = '${h.scans} scan \u00b7 ${numId(h.avg)} g/scan'
          '${h.campusPosition != null ? ' \u00b7 Kampus #${h.campusPosition} dari ${h.campusTotal}' : ''}';
    } else if (h.status == 'few') {
      main = Text('Belum masuk peringkat', style: nunito(14.4, t.text2, w: FontWeight.w800));
      sub = '${h.scans} scan (minimal ${w.minScans})';
    } else {
      main = Text('Tidak ada scan', style: nunito(14.4, t.text2, w: FontWeight.w800));
    }
    return Raise(
      depth: 3,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(formatRange(h.weekStart, h.weekEnd), style: nunito(12.8, t.text2, w: FontWeight.w800)),
            const SizedBox(height: 2),
            main,
            if (sub.isNotEmpty) Text(sub, style: nunito(12.5, t.text2, w: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }
}
