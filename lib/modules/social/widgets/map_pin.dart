import 'package:material_ui/material_ui.dart';

import 'social_theme.dart';

/// Pin kantin berbentuk tetesan dengan angka jumlah foto di tengahnya.
///
/// Bentuk dan warnanya sama dengan pin di peta Community versi web (SVG .cm-pin):
/// hijau / kuning / merah sesuai rata-rata CO2, abu-abu kalau belum ada foto.
class MapPin extends StatelessWidget {
  final int count;
  final String status;
  final bool selected;

  const MapPin({super.key, required this.count, required this.status, this.selected = false});

  static const double width = 36;
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.15 : 1,
      alignment: Alignment.bottomCenter,
      duration: const Duration(milliseconds: 150),
      child: CustomPaint(
        size: const Size(width, height),
        painter: _PinPainter(SocialColors.status(status)),
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: const Alignment(0, -0.42),
            child: Text(
              '$count',
              style: SocialText.fredoka(12, weight: FontWeight.w700, color: const Color(0xFF1F2A28)),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  final Color color;

  _PinPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Koordinat mengikuti viewBox 36x48 milik SVG di web, lalu diskalakan ke ukuran widget.
    canvas.scale(size.width / 36, size.height / 48);
    final body = Path()
      ..moveTo(18, 47)
      ..cubicTo(18, 47, 2, 29, 2, 18)
      ..arcToPoint(const Offset(34, 18), radius: const Radius.circular(16))
      ..cubicTo(34, 29, 18, 47, 18, 47)
      ..close();
    canvas.drawShadow(body, Colors.black, 3, false);
    canvas.drawPath(body, Paint()..color = color);
    // Kilau kecil di kiri atas.
    canvas.drawArc(
      const Rect.fromLTWH(6, 4, 24, 24),
      3.4,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(18, 18), 9.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => oldDelegate.color != color;
}
