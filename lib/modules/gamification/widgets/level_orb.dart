import 'package:flutter/material.dart';

class LevelOrb extends StatelessWidget {
  final int number;
  final double size;

  const LevelOrb({super.key, required this.number, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE0E5EC),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD5DAE1), Color(0xFFE8EDF4)],
        ),
        boxShadow: [
          // Outer shadows
          const BoxShadow(
            color: Color(0xFF48C828),
            offset: Offset(-5, -5),
            blurRadius: 10,
          ),
          const BoxShadow(
            color: Color(0xFF0D693B),
            offset: Offset(5, 5),
            blurRadius: 10,
          ),
        ],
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
                  number.toString(),
                  style: TextStyle(
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF454B55),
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
