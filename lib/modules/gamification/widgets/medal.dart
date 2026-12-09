import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/services/gamification_controller.dart';

class Medal extends StatelessWidget {
  final double size;
  final BadgeInfo badge;
  final DashboardController c;
  static const Color _green = Color(0xFF16A34A);

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  const Medal({
    super.key,
    this.size = 80,
    required this.badge,
    required this.c,
  });

  String _typeLabel(String criteriaType) => switch (criteriaType) {
    'scan_amount' => 'Scan',
    'streak_duration' => 'Streak',
    _ => 'Lencana',
  };

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return SizedBox(
      width: size + 8,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showBadgeDialog(badge, context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: buildMedal(badge: badge, size: size),
              ),
              const SizedBox(height: 10),
              Text(
                badge.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: badge.unlocked ? t.text : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMedal({required BadgeInfo badge, double size = 80}) {
    return SizedBox(
      width: size,
      height: size * 1.16,
      child: CustomPaint(
        painter: _BadgeAwardPainter(
          material: badge.material,
          unlocked: badge.unlocked,
          criteriaType: badge.criteriaType,
          threshold: badge.threshold,
        ),
      ),
    );
  }

  void _snack(
    String message, {
    bool error = false,
    required BuildContext context,
  }) {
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

  void _showBadgeDialog(BadgeInfo badge, BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildMedal(badge: badge, size: 96),
              const SizedBox(height: 16),
              Text(
                badge.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _typeLabel(badge.criteriaType),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                badge.description.isEmpty
                    ? 'Belum ada deskripsi.'
                    : badge.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    badge.unlocked ? Icons.check_circle : Icons.lock_outline,
                    size: 16,
                    color: badge.unlocked ? _green : Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      badge.unlocked
                          ? (badge.earnedAt != null
                                ? 'Diperoleh pada ${_formatDate(badge.earnedAt!)}'
                                : 'Sudah diperoleh')
                          : 'Belum terbuka',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: badge.unlocked
                            ? const Color(0xFF166534)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _green),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ),
              if (c.profile != null && c.profile!.isStaff) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      await c.deleteBadge(badge.code);

                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                      _snack('Lencana berhasil dihapus.', context: context);

                      await c.load();
                    },
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeAwardPainter extends CustomPainter {
  final BadgeMaterial material;
  final bool unlocked;
  final String criteriaType;
  final int threshold;

  const _BadgeAwardPainter({
    required this.material,
    required this.unlocked,
    required this.criteriaType,
    required this.threshold,
  });

  Color _tone(Color color) {
    if (unlocked) return color;
    if (color == material.baseColor) return const Color(0xFF9AA39F);
    if (color == material.shineColor) return const Color(0xFFE1E5E3);
    return const Color(0xFF69746F);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 116);
    final base = _tone(material.baseColor);
    final shine = _tone(material.shineColor);
    final shadow = _tone(material.shadowColor);

    final tails = Paint()..style = PaintingStyle.fill;
    final leftRibbon = Path()
      ..moveTo(31, 61)
      ..lineTo(24, 108)
      ..lineTo(43, 97)
      ..lineTo(49, 68)
      ..close();
    final rightRibbon = Path()
      ..moveTo(57, 68)
      ..lineTo(63, 97)
      ..lineTo(82, 108)
      ..lineTo(69, 61)
      ..close();
    tails.shader = LinearGradient(
      colors: [shadow, base, shine],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(const Rect.fromLTWH(20, 60, 65, 50));
    canvas.drawPath(leftRibbon, tails);
    canvas.drawPath(rightRibbon, tails);
    final ribbonFold = Paint()
      ..color = shadow.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawLine(const Offset(31, 68), const Offset(35, 99), ribbonFold);
    canvas.drawLine(const Offset(67, 68), const Offset(72, 99), ribbonFold);

    final center = const Offset(50, 43);
    final rosette = Path();
    for (var i = 0; i < 32; i++) {
      final angle = (i * math.pi / 16) - math.pi / 2;
      final radius = i.isEven ? 36.0 : 32.0;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        rosette.moveTo(point.dx, point.dy);
      } else {
        rosette.lineTo(point.dx, point.dy);
      }
    }
    rosette.close();
    canvas.drawShadow(rosette, shadow.withValues(alpha: 0.7), 4, true);
    canvas.drawPath(
      rosette,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [shine, base, shadow],
        ).createShader(const Rect.fromLTWH(14, 7, 72, 72)),
    );
    canvas.drawCircle(
      center,
      27,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          colors: [shine, base, shadow],
          stops: const [0, 0.62, 1],
        ).createShader(Rect.fromCircle(center: center, radius: 27)),
    );
    canvas.drawCircle(
      center,
      23,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = shine.withValues(alpha: 0.92),
    );

    if (criteriaType == 'scan_amount') {
      _drawCamera(canvas, center, shadow, shine);
    } else {
      _drawFlame(canvas, center, shadow, shine);
    }
    final number = TextPainter(
      text: TextSpan(
        text: '$threshold',
        style: TextStyle(
          color: shadow,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    number.paint(canvas, Offset(50 - number.width / 2, 52));

    if (!unlocked) _drawLock(canvas, center, shadow);
    _drawSparkle(canvas, const Offset(22, 38), shine, 3.1);
    _drawSparkle(canvas, const Offset(78, 38), shine, 3.1);
    canvas.restore();
  }

  void _drawCamera(Canvas canvas, Offset c, Color dark, Color light) {
    final path = Path()
      ..moveTo(c.dx - 13, c.dy - 6)
      ..lineTo(c.dx - 8, c.dy - 12)
      ..lineTo(c.dx - 1, c.dy - 12)
      ..lineTo(c.dx + 3, c.dy - 7)
      ..lineTo(c.dx + 12, c.dy - 7)
      ..quadraticBezierTo(c.dx + 15, c.dy - 7, c.dx + 15, c.dy - 3)
      ..lineTo(c.dx + 15, c.dy + 9)
      ..quadraticBezierTo(c.dx + 15, c.dy + 12, c.dx + 12, c.dy + 12)
      ..lineTo(c.dx - 12, c.dy + 12)
      ..quadraticBezierTo(c.dx - 15, c.dy + 12, c.dx - 15, c.dy + 9)
      ..lineTo(c.dx - 15, c.dy - 3)
      ..quadraticBezierTo(c.dx - 15, c.dy - 6, c.dx - 13, c.dy - 6)
      ..close();
    canvas.drawPath(path, Paint()..color = dark);
    canvas.drawCircle(c, 6.2, Paint()..color = light);
    canvas.drawCircle(c, 3.7, Paint()..color = dark);
    canvas.drawCircle(const Offset(60, 37), 1.6, Paint()..color = light);
  }

  void _drawFlame(Canvas canvas, Offset c, Color dark, Color light) {
    final flame = Path()
      ..moveTo(c.dx, c.dy - 17)
      ..cubicTo(c.dx + 2, c.dy - 8, c.dx + 13, c.dy - 5, c.dx + 13, c.dy + 4)
      ..cubicTo(c.dx + 13, c.dy + 14, c.dx + 6, c.dy + 18, c.dx, c.dy + 17)
      ..cubicTo(c.dx - 10, c.dy + 16, c.dx - 14, c.dy + 9, c.dx - 12, c.dy + 2)
      ..cubicTo(c.dx - 11, c.dy - 4, c.dx - 6, c.dy - 8, c.dx - 5, c.dy - 15)
      ..cubicTo(c.dx, c.dy - 11, c.dx + 1, c.dy - 5, c.dx + 1, c.dy - 1)
      ..cubicTo(c.dx + 5, c.dy - 5, c.dx + 3, c.dy - 12, c.dx, c.dy - 17)
      ..close();
    canvas.drawPath(flame, Paint()..color = dark);
    final inner = Path()
      ..moveTo(c.dx, c.dy + 10)
      ..cubicTo(c.dx - 7, c.dy + 8, c.dx - 5, c.dy, c.dx, c.dy - 4)
      ..cubicTo(c.dx + 1, c.dy + 1, c.dx + 7, c.dy + 3, c.dx + 5, c.dy + 8)
      ..cubicTo(c.dx + 4, c.dy + 10, c.dx + 2, c.dy + 11, c.dx, c.dy + 10)
      ..close();
    canvas.drawPath(inner, Paint()..color = light);
  }

  void _drawLock(Canvas canvas, Offset c, Color color) {
    final lock = Paint()..color = color.withValues(alpha: 0.92);
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 1), width: 17, height: 13),
      const Radius.circular(3),
    );
    canvas.drawRRect(body, lock);
    final arc = Path()
      ..moveTo(c.dx - 5, c.dy - 4)
      ..lineTo(c.dx - 5, c.dy - 7)
      ..quadraticBezierTo(c.dx - 5, c.dy - 15, c.dx, c.dy - 15)
      ..quadraticBezierTo(c.dx + 5, c.dy - 15, c.dx + 5, c.dy - 7)
      ..lineTo(c.dx + 5, c.dy - 4);
    canvas.drawPath(
      arc,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy + 1),
      1.4,
      Paint()..color = Colors.white,
    );
  }

  void _drawSparkle(Canvas canvas, Offset c, Color color, double radius) {
    final path = Path()
      ..moveTo(c.dx, c.dy - radius)
      ..quadraticBezierTo(c.dx + 1, c.dy - 1, c.dx + radius, c.dy)
      ..quadraticBezierTo(c.dx + 1, c.dy + 1, c.dx, c.dy + radius)
      ..quadraticBezierTo(c.dx - 1, c.dy + 1, c.dx - radius, c.dy)
      ..quadraticBezierTo(c.dx - 1, c.dy - 1, c.dx, c.dy - radius)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BadgeAwardPainter oldDelegate) =>
      oldDelegate.material != material ||
      oldDelegate.unlocked != unlocked ||
      oldDelegate.criteriaType != criteriaType ||
      oldDelegate.threshold != threshold;
}
