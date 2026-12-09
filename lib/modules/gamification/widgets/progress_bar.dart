
import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

class ProgressBar extends StatefulWidget {
  const ProgressBar({
    super.key,
    required this.percentage,
    this.height = 20.0,
    this.duration = const Duration(seconds: 2),
    this.backgroundColor = const Color(0xFFEAEAEA),
    this.color = const Color(0xFF0A6B57),
  });

  final double percentage;
  final double height;
  final Duration duration;
  final Color backgroundColor;
  final Color color;

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _gradientStops = [0.0, 0.1, 0.50, 0.6, 1.0];

  List<Color> get _gradientColors => [
        widget.color,
        Color.lerp(widget.color, Colors.white, 0.35)!,
        widget.color,
        Color.lerp(widget.color, Colors.white, 0.35)!,
        widget.color,
      ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      _controller
        ..reset()
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final progress = widget.percentage.isFinite
        ? widget.percentage.clamp(0.0, 1.0)
        : 0.0;

    final height = widget.height.isFinite
        ? widget.height.clamp(1.0, double.infinity)
        : 20.0;

    final borderRadius = BorderRadius.circular(height / 2);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: t.isDark ? t.surface2 : widget.backgroundColor),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                heightFactor: 1,
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return ShaderMask(
                        shaderCallback: (bounds) {
                          final offset = _controller.value * 2;

                          return LinearGradient(
                            begin: Alignment(-1 + offset, 0),
                            end: Alignment(1 + offset, 0),
                            colors: _gradientColors,
                            stops: _gradientStops,
                            tileMode: TileMode.repeated,
                          ).createShader(bounds);
                        },
                        blendMode: BlendMode.src,
                        child: child,
                      );
                    },
                    child: const ColoredBox(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
