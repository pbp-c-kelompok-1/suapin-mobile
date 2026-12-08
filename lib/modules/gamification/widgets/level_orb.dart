import 'package:material_ui/material_ui.dart';

class LevelOrb extends StatelessWidget {
  final int level;
  final double size;
  final Color color;

  const LevelOrb({
    super.key,
    required this.level,
    required this.color,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFEAF7F1),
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
                  Colors.black.withValues(alpha: 0.125),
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
                    color: Colors.black.withValues(alpha: 0.75),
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
