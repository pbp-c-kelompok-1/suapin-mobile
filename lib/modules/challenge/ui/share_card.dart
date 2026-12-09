import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/challenge_models.dart';

/// Data kartu bagikan (sama dengan shareData() di laporan.js).
class ShareCardData {
  final String name, range;
  final int? position, campusPosition;
  final int total, campusTotal, scans;
  final double kg, avg, cap;
  final List<ChWeekBar> weekly;
  const ShareCardData({
    required this.name,
    required this.range,
    required this.position,
    required this.total,
    required this.campusPosition,
    required this.campusTotal,
    required this.kg,
    required this.scans,
    required this.avg,
    required this.weekly,
    required this.cap,
  });
}

String shareText(ShareCardData d) {
  final base = d.position != null
      ? 'Minggu ${d.range}: aku peringkat ${d.position} dari ${numId(d.total)} pengguna di Suap.in, rata-rata ${numId(d.avg)} g CO\u2082 per scan.'
      : 'Laporan mingguanku di Suap.in (${d.range}): ${fmt1(d.kg)} kg CO\u2082 dari ${numId(d.scans)} scan.';
  return '$base Yuk ikut kurangi jejak karbon makananmu!';
}

const double _w = 1080, _h = 1920;

FontWeight _fw(int w) => w >= 700 ? FontWeight.w700 : (w >= 600 ? FontWeight.w600 : FontWeight.w500);

/// Menggambar kartu 1080x1920 persis seperti renderShareCard() di share.js, hasilnya PNG.
Future<Uint8List> renderShareCardPng(ShareCardData d) async {
  await GoogleFonts.pendingFonts([
    GoogleFonts.fredoka(fontWeight: FontWeight.w500),
    GoogleFonts.fredoka(fontWeight: FontWeight.w600),
    GoogleFonts.fredoka(fontWeight: FontWeight.w700),
  ]);

  final rec = ui.PictureRecorder();
  final c = Canvas(rec, const Rect.fromLTWH(0, 0, _w, _h));

  Paint fill(Color col) => Paint()..color = col;
  void rr(double x, double y, double w, double h, double r, Paint p) =>
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), p);

  double text(String s, double x, double y,
      {double size = 40, int weight = 600, Color color = const Color(0xFF0F2A24), bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: GoogleFonts.fredoka(fontSize: size, fontWeight: _fw(weight), color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(c, Offset(center ? x - tp.width / 2 : x, y - base));
    return tp.width;
  }

  void leaf(double cx, double cy, double s, Color col) {
    c.save();
    c.translate(cx, cy);
    c.scale(s, s);
    final path = Path()
      ..moveTo(0, -30)
      ..cubicTo(34, -22, 34, 22, 0, 30)
      ..cubicTo(-34, 22, -34, -22, 0, -30);
    c.drawPath(path, fill(col));
    c.restore();
  }

  ui.Image? logoImg;
  try {
    final data = await rootBundle.load('assets/images/logo.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    logoImg = frame.image;
  } catch (_) {}

  const ink = Color(0xFF0F2A24);
  const soft = Color(0xFF4B6660);
  const teal = Color(0xFF0B8F86);

  // latar
  c.drawRect(
    const Rect.fromLTWH(0, 0, _w, _h),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(_w, _h),
        const [Color(0xFF0B8F86), Color(0xFF1EA854)],
      ),
  );
  // lingkaran dekoratif
  final deco = fill(Colors.white.withValues(alpha: 0.08));
  c.drawCircle(const Offset(960, 220), 260, deco);
  c.drawCircle(const Offset(80, 1700), 320, deco);

  // header
  rr(80, 90, 96, 96, 28, fill(Colors.white));
  if (logoImg != null) {
    // Crop hanya bagian emblem daun (72% atas) agar logo terlihat jelas di kartu share.
    c.drawImageRect(
      logoImg,
      Rect.fromLTWH(0, 0, logoImg.width.toDouble(), logoImg.height * 0.72),
      const Rect.fromLTWH(90, 98, 76, 80),
      Paint()..filterQuality = FilterQuality.high,
    );
  } else {
    leaf(128, 138, 1.15, teal);
  }
  text('Suap.in', 200, 160, size: 72, weight: 700, color: Colors.white);
  text('Laporan mingguan', 80, 290, size: 44, weight: 500, color: Colors.white.withValues(alpha: 0.85));
  text(d.range, 80, 360, size: 62, weight: 700, color: Colors.white);

  // panel utama
  rr(60, 430, _w - 120, 1210, 56, fill(Colors.white));
  text(d.name, 120, 530, size: 46, weight: 600, color: soft);

  if (d.position != null) {
    text('Peringkat', 120, 650, size: 56, weight: 500, color: soft);
    final numW = text('${d.position}', 120, 860, size: 230, weight: 700, color: teal);
    text('dari ${numId(d.total)} pengguna', 120 + numW + 36, 860, size: 52, weight: 600, color: ink);
    if (d.campusPosition != null) {
      text('Kampus: peringkat ${d.campusPosition} dari ${numId(d.campusTotal)}', 120, 940,
          size: 46, weight: 600, color: soft);
    }
  } else {
    text('Pejuang rendah karbon', 120, 700, size: 76, weight: 700, color: teal);
    text('Sedang mengumpulkan scan pertama', 120, 780, size: 46, weight: 500, color: soft);
  }

  // tiga angka utama
  final boxes = [
    [fmt1(d.kg), 'kg CO\u2082 minggu ini'],
    [numId(d.scans), 'scan makanan'],
    [numId(d.avg), 'g CO\u2082 per scan'],
  ];
  const bw = 260.0, gap = 30.0, bx0 = 120.0, by = 1010.0;
  for (var i = 0; i < boxes.length; i++) {
    final x = bx0 + i * (bw + gap);
    rr(x, by, bw, 220, 36, fill(const Color(0xFFEAF7F2)));
    text(boxes[i][0], x + bw / 2, by + 110, size: 74, weight: 700, color: ink, center: true);
    text(boxes[i][1], x + bw / 2, by + 168, size: 27, weight: 600, color: soft, center: true);
  }

  // grafik 7 hari
  text('Emisi harian', 120, 1320, size: 40, weight: 600, color: soft);
  final cap = d.cap > 0 ? d.cap : 2.0;
  final maxV = [cap, ...d.weekly.map((e) => e.v), 0.1].reduce(math.max) * 1.15;
  const chartTop = 1350.0, chartH = 190.0, chartL = 120.0, chartW = _w - 240;
  const colW = chartW / 7;
  for (var i = 0; i < d.weekly.length; i++) {
    final w = d.weekly[i];
    final cx = chartL + colW * i + colW / 2;
    const bwid = 70.0;
    if (w.hasData) {
      final h = math.max(10.0, w.v / maxV * chartH);
      rr(cx - bwid / 2, chartTop + chartH - h, bwid, h, 16,
          fill(w.v > cap ? const Color(0xFFE5484D) : const Color(0xFF1EA854)));
    } else {
      rr(cx - bwid / 2, chartTop + chartH - 10, bwid, 10, 5, fill(const Color(0xFFE3EFEA)));
    }
    text(w.d, cx, chartTop + chartH + 44, size: 30, weight: 600, color: soft, center: true);
  }
  final capY = chartTop + chartH - cap / maxV * chartH;
  final dash = Paint()
    ..color = const Color(0xFFF5A623)
    ..strokeWidth = 4
    ..style = PaintingStyle.stroke;
  for (double x = chartL; x < chartL + chartW; x += 24) {
    c.drawLine(Offset(x, capY), Offset(math.min(x + 14, chartL + chartW), capY), dash);
  }

  // footer
  text('Yuk kurangi jejak karbon', _w / 2, 1760, size: 54, weight: 700, color: Colors.white, center: true);
  text('dari makanan sehari-hari.', _w / 2, 1830, size: 54, weight: 700, color: Colors.white, center: true);

  final pic = rec.endRecording();
  final img = await pic.toImage(_w.toInt(), _h.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}
