import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/icons_data.dart';

/// Warna merek (sama dengan tokens.css di web / TND Color System).
class ChC {
  static const teal50 = Color(0xFFE6FBFA);
  static const teal100 = Color(0xFFC0F5F2);
  static const teal300 = Color(0xFF4DD8CE);
  static const teal400 = Color(0xFF22BFB4);
  static const teal500 = Color(0xFF0DA69B);
  static const teal600 = Color(0xFF0A8880);
  static const teal700 = Color(0xFF086866);
  static const teal800 = Color(0xFF07514D);
  static const blue400 = Color(0xFF4B90FF);
  static const blue500 = Color(0xFF2F80ED);
  static const blue600 = Color(0xFF2166C7);
  static const blue700 = Color(0xFF1A4FA0);
  static const blue800 = Color(0xFF143C79);
  static const green50 = Color(0xFFEAFBF0);
  static const green300 = Color(0xFF63D68C);
  static const green400 = Color(0xFF35C06A);
  static const green500 = Color(0xFF1EA854);
  static const green600 = Color(0xFF178A44);
  static const green700 = Color(0xFF126C36);
  static const green800 = Color(0xFF0D5029);
  static const lime = Color(0xFF00E676);
  static const warn = Color(0xFFF5A623);
  static const danger = Color(0xFFEB4848);
}

/// Token mode terang / gelap (tokens.css).
class ChT {
  final bool isDark;
  final Color bg, surface, surface2, text, text2, border, shD, shL;
  final Color cta, ctaEdge, ctaGlow, ok, okEdge, xpA, xpB;

  const ChT._({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.text,
    required this.text2,
    required this.border,
    required this.shD,
    required this.shL,
    required this.ctaGlow,
  })  : cta = ChC.blue500,
        ctaEdge = ChC.blue700,
        ok = ChC.green500,
        okEdge = ChC.green700,
        xpA = const Color(0xFF116C36),
        xpB = const Color(0xFF096B5D);

  static const light = ChT._(
    isDark: false,
    bg: Color(0xFFEAF7F1),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF5FBF8),
    text: Color(0xFF12201D),
    text2: Color(0xFF5B6B66),
    border: Color(0xFFE4E9E8),
    shD: Color(0xFFBFDCCF),
    shL: Color(0xFFFFFFFF),
    ctaGlow: Color(0x592F80ED),
  );

  static const night = ChT._(
    isDark: true,
    bg: Color(0xFF0E1815),
    surface: Color(0xFF15231F),
    surface2: Color(0xFF1A2B26),
    text: Color(0xFFEAF7F1),
    text2: Color(0xFF93A9A1),
    border: Color(0xFF22362F),
    shD: Color(0xFF080F0D),
    shL: Color(0xFF1F332C),
    ctaGlow: Color(0x402F80ED),
  );

  Color get tealText => isDark ? ChC.teal300 : ChC.teal600;
  Color get greenText => isDark ? ChC.green300 : ChC.green700;
  Color get streakText => isDark ? ChC.warn : const Color(0xFFC77C00);
}

/// Penyimpan mode terang/gelap khusus halaman challenge.
class ChThemeController extends ValueNotifier<bool> {
  ChThemeController() : super(false);
  void toggle() => value = !value;
}

class ChScope extends InheritedNotifier<ChThemeController> {
  const ChScope({super.key, required ChThemeController controller, required super.child})
      : super(notifier: controller);

  static ChT of(BuildContext context) {
    final s = context.dependOnInheritedWidgetOfExactType<ChScope>();
    return (s?.notifier?.value ?? false) ? ChT.night : ChT.light;
  }

  static ChThemeController ctrl(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ChScope>()!.notifier!;
}

TextStyle fredoka(double size, Color color, {FontWeight w = FontWeight.w600, double? height}) =>
    GoogleFonts.fredoka(fontSize: size, color: color, fontWeight: w, height: height);

TextStyle nunito(double size, Color color, {FontWeight w = FontWeight.w600, double? height}) =>
    GoogleFonts.nunito(fontSize: size, color: color, fontWeight: w, height: height);

/// Warna + sisi bawah untuk "tone" (tone-green, tone-blue, dst di CSS).
({Color col, Color edge}) toneOf(String tone) {
  switch (tone) {
    case 'green':
      return (col: ChC.green500, edge: ChC.green700);
    case 'blue':
      return (col: ChC.blue500, edge: ChC.blue700);
    case 'amber':
      return (col: ChC.warn, edge: const Color(0xFFB87400));
    case 'red':
      return (col: ChC.danger, edge: const Color(0xFFA82D2D));
    case 'purple':
      return (col: const Color(0xFF8B5CF6), edge: const Color(0xFF6D3FD0));
    default:
      return (col: ChC.teal500, edge: ChC.teal700);
  }
}

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// Ikon yang sama persis dengan sprite SVG di web (stroke 2.2, ujung membulat).
class ChIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final Color? fill;
  const ChIcon(this.name, {super.key, this.size = 20, required this.color, this.fill});

  @override
  Widget build(BuildContext context) {
    final inner = kIconInner[name] ?? kIconInner['bell']!;
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="${fill == null ? 'none' : _hex(fill!)}" stroke="${_hex(color)}" '
        'stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}

/// Kartu timbul (.raise / .raise-sm).
class Raise extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double depth;
  final Color? color;
  final Gradient? gradient;
  final Border? border;
  const Raise({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.depth = 9,
    this.color,
    this.gradient,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final blur = depth * 2.2;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? t.surface) : null,
        gradient: gradient,
        border: border,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: t.shD, offset: Offset(depth, depth), blurRadius: blur),
          BoxShadow(color: t.shL, offset: Offset(-depth, -depth), blurRadius: blur),
        ],
      ),
      child: child,
    );
  }
}

/// Kotak cekung (.inset): bayangan di dalam, seperti `inset` di CSS.
class InsetBox extends StatelessWidget {
  final Widget? child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double depth;
  final double blur;
  final Color? color;
  final double? height;
  const InsetBox({
    super.key,
    this.child,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.depth = 4,
    this.blur = 9,
    this.color,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final box = CustomPaint(
      painter: _InsetPainter(
        radius: radius,
        depth: depth,
        blur: blur,
        fill: color ?? t.bg,
        dark: t.shD,
        light: t.shL,
      ),
      child: Padding(padding: padding, child: child),
    );
    return height == null ? box : SizedBox(height: height, width: double.infinity, child: box);
  }
}

class _InsetPainter extends CustomPainter {
  final double radius, depth, blur;
  final Color fill, dark, light;
  _InsetPainter({
    required this.radius,
    required this.depth,
    required this.blur,
    required this.fill,
    required this.dark,
    required this.light,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(radius, size.shortestSide / 2);
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));
    canvas.drawRRect(rrect, Paint()..color = fill);
    canvas.save();
    canvas.clipRRect(rrect);
    void shadow(Color c, double dx, double dy) {
      final outer = Path()
        ..addRect(Rect.fromLTWH(-80, -80, size.width + 160, size.height + 160));
      final hole = Path()..addRRect(rrect.shift(Offset(dx, dy)));
      final p = Path.combine(PathOperation.difference, outer, hole);
      canvas.drawPath(
        p,
        Paint()
          ..color = c
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
      );
    }

    shadow(dark, depth, depth);
    shadow(light, -depth, -depth);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InsetPainter old) =>
      old.fill != fill || old.dark != dark || old.light != light || old.depth != depth;
}

enum ChBtnKind { cta, ok, ghost }

/// Tombol "chunky" ala Duolingo (.btn).
class ChunkyButton extends StatefulWidget {
  final String label;
  final String? icon;
  final ChBtnKind kind;
  final bool small;
  final bool expand;
  final VoidCallback? onPressed;
  const ChunkyButton({
    super.key,
    required this.label,
    this.icon,
    this.kind = ChBtnKind.cta,
    this.small = false,
    this.expand = false,
    this.onPressed,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final disabled = widget.onPressed == null;
    final sm = widget.small;
    final radius = sm ? 14.0 : 18.0;
    final pad = sm
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 9)
        : const EdgeInsets.symmetric(horizontal: 22, vertical: 13);
    final fs = sm ? 14.4 : 16.0;

    Color bg;
    Color fg;
    List<BoxShadow> shadows;
    Color edge = t.ctaEdge;
    Color glow = t.ctaGlow;
    switch (widget.kind) {
      case ChBtnKind.ok:
        bg = t.ok;
        fg = Colors.white;
        edge = t.okEdge;
        glow = ChC.green500.withValues(alpha: 0.32);
        break;
      case ChBtnKind.ghost:
        bg = t.surface;
        fg = t.cta;
        glow = Colors.transparent;
        break;
      case ChBtnKind.cta:
        bg = t.cta;
        fg = Colors.white;
        break;
    }

    if (disabled) {
      final label = _label(t.text2, fs);
      final box = InsetBox(
        radius: radius,
        depth: 3,
        blur: 7,
        padding: pad,
        child: Center(widthFactor: 1, child: label),
      );
      return widget.expand ? SizedBox(width: double.infinity, child: box) : box;
    }

    if (widget.kind == ChBtnKind.ghost) {
      final d = sm ? 4.0 : 5.0;
      shadows = _down
          ? const []
          : [
              BoxShadow(color: t.shD, offset: Offset(d, d), blurRadius: d * 2.2),
              BoxShadow(color: t.shL, offset: Offset(-d, -d), blurRadius: d * 2.2),
            ];
    } else {
      final lift = sm ? 4.0 : 5.0;
      shadows = _down
          ? [
              BoxShadow(color: edge, offset: const Offset(0, 1)),
              BoxShadow(color: glow, offset: const Offset(0, 4), blurRadius: 8),
            ]
          : [
              BoxShadow(color: edge, offset: Offset(0, lift)),
              BoxShadow(color: glow, offset: Offset(0, sm ? 8 : 12), blurRadius: sm ? 14 : 22),
            ];
    }

    final btn = GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, (_down && widget.kind != ChBtnKind.ghost) ? 4 : 0, 0),
        padding: pad,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadows,
        ),
        child: _label(fg, fs),
      ),
    );
    return widget.expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }

  Widget _label(Color fg, double fs) => Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            ChIcon(widget.icon!, size: fs * 1.25, color: fg),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(widget.label,
                textAlign: TextAlign.center, style: fredoka(fs, fg)),
          ),
        ],
      );
}

/// Chip bulat kecil di topbar (.chip).
class ChChip extends StatelessWidget {
  final Widget child;
  const ChChip({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(color: t.shD, offset: const Offset(4, 4), blurRadius: 10),
          BoxShadow(color: t.shL, offset: const Offset(-4, -4), blurRadius: 10),
        ],
      ),
      child: child,
    );
  }
}

/// Judul bagian + keterangan kecil di kanan (.sec-head).
class SecHead extends StatelessWidget {
  final String title;
  final String? trailing;
  const SecHead(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(child: Text(title, style: fredoka(21.6, t.text))),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            Text(trailing!, style: nunito(14, t.text2, w: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

/// Maskot PNG dengan animasi naik-turun (bob) dan "cheer" saat ada hadiah.
class Mascot extends StatefulWidget {
  final String pose;
  final double size;
  final int cheerTick;
  const Mascot({super.key, this.pose = 'menyapa', this.size = 132, this.cheerTick = 0});

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _bob =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
        ..repeat(reverse: true);
  late final AnimationController _cheer =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void didUpdateWidget(covariant Mascot old) {
    super.didUpdateWidget(old);
    if (old.cheerTick != widget.cheerTick) _cheer.forward(from: 0);
  }

  @override
  void dispose() {
    _bob.dispose();
    _cheer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bob, _cheer]),
      builder: (context, child) {
        final dy = -6 * Curves.easeInOut.transform(_bob.value);
        final c = _cheer.value;
        final scale = 1 + 0.18 * math.sin(c * math.pi);
        final angle = (c < 0.5 ? -1 : 1) * 0.1 * math.sin(c * math.pi);
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: angle, child: Transform.scale(scale: scale, child: child)),
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Image.asset('assets/images/${widget.pose}.png', fit: BoxFit.contain),
      ),
    );
  }
}

OverlayEntry? _toastEntry;
Timer? _toastTimer;

void _safeRemove(OverlayEntry? e) {
  try {
    e?.remove();
  } catch (_) {/* sudah dilepas */}
}

/// Toast hijau yang meluncur dari atas layar (sama dengan .toast di web).
void chToast(BuildContext context, String message, {String icon = 'check', int ms = 2200}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _toastTimer?.cancel();
  _safeRemove(_toastEntry);
  final entry = OverlayEntry(builder: (_) => _ToastView(message: message, icon: icon, ms: ms));
  _toastEntry = entry;
  overlay.insert(entry);
  _toastTimer = Timer(Duration(milliseconds: ms + 700), () {
    _safeRemove(entry);
    if (_toastEntry == entry) _toastEntry = null;
  });
}

class _ToastView extends StatefulWidget {
  final String message, icon;
  final int ms;
  const _ToastView({required this.message, required this.icon, required this.ms});

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _t = Timer(Duration(milliseconds: widget.ms), () {
      if (mounted) _c.reverse();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alert = widget.icon == 'alert';
    final col = alert ? ChC.danger : ChC.green500;
    final edge = alert ? const Color(0xFFA82D2D) : ChC.green700;
    final top = MediaQuery.of(context).padding.top + 24;
    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final v = Curves.easeOutBack.transform(_c.value.clamp(0.0, 1.0));
            return Transform.translate(
              offset: Offset(0, -(1 - v) * 120),
              child: Opacity(opacity: _c.value.clamp(0.0, 1.0), child: child),
            );
          },
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                decoration: BoxDecoration(
                  color: col,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [
                    BoxShadow(color: edge, offset: const Offset(0, 5)),
                    BoxShadow(color: col.withValues(alpha: 0.4), offset: const Offset(0, 14), blurRadius: 26),
                  ],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  ChIcon(widget.icon, size: 20, color: Colors.white),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(widget.message,
                        textAlign: TextAlign.center, style: fredoka(16, Colors.white)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Confetti (sama dengan confetti() di fx.js): serpihan warna jatuh dari titik asal.
void chConfetti(BuildContext context, {int n = 40, Offset? origin}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final size = MediaQuery.of(context).size;
  final o = origin ?? Offset(size.width / 2, size.height / 3);
  OverlayEntry? entry;
  entry = OverlayEntry(
    builder: (_) => _ConfettiView(origin: o, n: n, onDone: () => _safeRemove(entry)),
  );
  overlay.insert(entry);
}

class _Particle {
  final double dx, dy, rot, frac;
  final Color color;
  const _Particle(this.dx, this.dy, this.rot, this.frac, this.color);
}

class _ConfettiView extends StatefulWidget {
  final Offset origin;
  final int n;
  final VoidCallback onDone;
  const _ConfettiView({required this.origin, required this.n, required this.onDone});

  @override
  State<_ConfettiView> createState() => _ConfettiViewState();
}

class _ConfettiViewState extends State<_ConfettiView> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  late final List<_Particle> _ps;

  @override
  void initState() {
    super.initState();
    const cols = [
      Color(0xFF00E676), Color(0xFF0DA69B), Color(0xFF2F80ED),
      Color(0xFFF5A623), Color(0xFF74ACFF), Color(0xFF63D68C),
    ];
    final r = math.Random();
    _ps = List.generate(widget.n, (i) {
      final a = r.nextDouble() * math.pi * 2;
      final d = 90 + r.nextDouble() * 190;
      return _Particle(
        math.cos(a) * d,
        math.sin(a) * d + 120,
        (r.nextDouble() * 720 - 360) * math.pi / 180,
        (900 + r.nextDouble() * 800) / 1700,
        cols[i % cols.length],
      );
    });
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Stack(children: [for (final p in _ps) _piece(p)]),
        ),
      ),
    );
  }

  Widget _piece(_Particle p) {
    final t = (_c.value / p.frac).clamp(0.0, 1.0);
    final e = const Cubic(0.2, 0.7, 0.4, 1).transform(t);
    return Positioned(
      left: widget.origin.dx + p.dx * e,
      top: widget.origin.dy + p.dy * e,
      child: Opacity(
        opacity: 1 - t,
        child: Transform.rotate(
          angle: p.rot * e,
          child: Container(
            width: 10,
            height: 14,
            decoration: BoxDecoration(color: p.color, borderRadius: BorderRadius.circular(3)),
          ),
        ),
      ),
    );
  }
}

class _AnyDeviceScroll extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

/// Daftar geser horizontal yang bisa digeser pakai mouse/touchpad, roda mouse,
/// dan punya scrollbar yang bisa diseret (untuk laptop/emulator).
class ChHScroll extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollController controller) builder;
  const ChHScroll({super.key, required this.builder});

  @override
  State<ChHScroll> createState() => _ChHScrollState();
}

class _ChHScrollState extends State<ChHScroll> {
  final _c = ScrollController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onSignal(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !_c.hasClients) return;
    final max = _c.position.maxScrollExtent;
    if (max <= 0) return;
    final delta = e.scrollDelta.dx != 0 ? e.scrollDelta.dx : e.scrollDelta.dy;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) {
      _c.jumpTo((_c.offset + delta).clamp(0.0, max).toDouble());
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: _AnyDeviceScroll(),
      child: Listener(
        onPointerSignal: _onSignal,
        child: Scrollbar(
          controller: _c,
          thumbVisibility: true,
          interactive: true,
          thickness: 6,
          radius: const Radius.circular(99),
          child: widget.builder(context, _c),
        ),
      ),
    );
  }
}

/// Kartu "belum ada data" + tombol alternatif (emptyCard di empty.js).
class EmptyCard extends StatelessWidget {
  final String title;
  final String text;
  final String? pose;
  final bool flat;
  final List<Widget> actions;
  const EmptyCard({
    super.key,
    required this.title,
    required this.text,
    this.pose,
    this.flat = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final body = Column(
      children: [
        if (pose != null) ...[
          Mascot(pose: pose!, size: 108),
          const SizedBox(height: 6),
        ],
        Text(title, textAlign: TextAlign.center, style: fredoka(18, t.text)),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: nunito(14.5, t.text2, w: FontWeight.w700)),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 18),
          Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: actions),
        ],
      ],
    );
    if (flat) return Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: body);
    return Raise(
      radius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: SizedBox(width: double.infinity, child: body),
    );
  }
}
