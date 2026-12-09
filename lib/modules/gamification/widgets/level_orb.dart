import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

class LevelOrb extends StatelessWidget {
  final int level;
  final double size;
  final Color color;
  final ChT theme;

  const LevelOrb({
    super.key,
    required this.level,
    required this.color,
    required this.theme,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.bg,
      ),
      child: Stack(
        children: [
          // Inner shadow simulation
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment(0.05, 0.05),
                colors: [
                  Colors.transparent,
                  theme.isDark ? theme.shL : Colors.black.withValues(alpha: 0.125),
                ],
                stops: const [0.9, 1.0],
              ),
            ),
          ),

          // Centered number
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Level",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                Text(
                  level.toString(),
                  style: TextStyle(
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
