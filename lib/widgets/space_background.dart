import 'dart:math';

import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';

/// A gently animated deep-space backdrop: a dark green gradient, soft
/// blurred nebula glows, and a field of slowly twinkling stars.
class SpaceBackground extends StatefulWidget {
  const SpaceBackground({super.key, this.child});

  final Widget? child;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _stars = List.generate(70, (index) => _Star.random(Random(index * 97)));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.spaceDeep,
            AppColors.spaceMid,
            AppColors.spaceNebula,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _NebulaBlob(radius: 220, opacity: 0.35),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _NebulaBlob(radius: 260, opacity: 0.25),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _StarfieldPainter(
                  stars: _stars,
                  progress: _controller.value,
                ),
              );
            },
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _NebulaBlob extends StatelessWidget {
  const _NebulaBlob({required this.radius, required this.opacity});

  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius,
      height: radius,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.mint.withValues(alpha: opacity),
            AppColors.mint.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

class _Star {
  const _Star({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.phase,
  });

  final double dx;
  final double dy;
  final double radius;
  final double phase;

  factory _Star.random(Random random) {
    return _Star(
      dx: random.nextDouble(),
      dy: random.nextDouble(),
      radius: 0.6 + random.nextDouble() * 1.4,
      phase: random.nextDouble() * 2 * pi,
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({required this.stars, required this.progress});

  final List<_Star> stars;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.mintBright;
    final angle = progress * 2 * pi;

    for (final star in stars) {
      final twinkle = 0.4 + 0.6 * (0.5 + 0.5 * sin(angle + star.phase));
      paint.color = AppColors.mintBright.withValues(alpha: twinkle * 0.85);
      canvas.drawCircle(
        Offset(star.dx * size.width, star.dy * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
