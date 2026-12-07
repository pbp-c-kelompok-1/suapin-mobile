import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';

class Medal extends StatelessWidget {
  final IconData icon;
  final double size;
  final BadgeMaterial material;
  final bool unlocked;

  const Medal({
    super.key,
    required this.icon,
    this.size = 80,
    this.material = BadgeMaterial.bronze,
    required this.unlocked
  });

  Color toGrayscale(Color color) {
    final luminance = color.computeLuminance();

    return Color.fromRGBO(
      (luminance * 255).round(),
      (luminance * 255).round(),
      (luminance * 255).round(),
      0.25,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color base = unlocked ? material.baseColor : toGrayscale(material.baseColor);
    final Color shine = unlocked ? material.shineColor : toGrayscale(material.shineColor);
    final Color shadow = unlocked ? material.shadowColor : toGrayscale(material.shadowColor);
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
          BoxShadow(
            color: shadow,
            offset: Offset(0, 5),
            blurRadius: 0.0,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Inner shadow simulation
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  base,
                  base,

                  shine,
                  shine,

                  base,
                  base,

                  shine,
                  shine,

                  base,
                  base,
                ],
                stops: [
                  0.0,
                  0.25,
                  0.25,
                  0.38, // First stripe

                  0.43,
                  0.55,

                  0.55,
                  0.60, // Second stripe

                  0.65,
                  1.0,
                ],
              ),
            ),
          ),
          // Centered number
          Center(
            child: Icon(icon, size: size / 2, color: shadow),
          ),
        ],
      ),
    );
  }
}
