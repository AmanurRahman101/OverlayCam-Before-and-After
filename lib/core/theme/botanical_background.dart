import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Dark Botanical background: deep black canvas with abstract soft gradient
/// circles (pink / gold / terracotta) blurred and overlapping, plus thin
/// vertical accent lines. Motion is intentionally subtle - a slow drift.
class BotanicalBackground extends StatefulWidget {
  const BotanicalBackground({super.key, required this.child});

  final Widget child;

  @override
  State<BotanicalBackground> createState() => _BotanicalBackgroundState();
}

class _BotanicalBackgroundState extends State<BotanicalBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ColoredBox(
          color: AppTheme.background,
          child: SizedBox.expand(),
        ),
        // Thin vertical accent rails.
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _RailsPainter()),
          ),
        ),
        // Abstract soft gradient circles.
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 56, sigmaY: 56),
                  child: CustomPaint(painter: _CirclesPainter(_controller.value)),
                );
              },
            ),
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

class _CirclesPainter extends CustomPainter {
  _CirclesPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = t * 2 * math.pi;

    void circle(Color color, Offset center, double radius, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);
      canvas.drawCircle(center, radius, Paint()..shader = shader);
    }

    // Soft pink - upper left.
    circle(
      AppTheme.softPink,
      Offset(w * (0.18 + 0.02 * math.sin(a)), h * (0.22 + 0.02 * math.cos(a))),
      w * 0.32,
      0.32,
    );
    // Gold - center right.
    circle(
      AppTheme.gold,
      Offset(
        w * (0.82 + 0.02 * math.sin(a * 0.8)),
        h * (0.40 + 0.02 * math.cos(a * 0.8)),
      ),
      w * 0.28,
      0.22,
    );
    // Terracotta - bottom center.
    circle(
      AppTheme.terracotta,
      Offset(
        w * (0.50 + 0.02 * math.sin(a * 0.6 + 1.5)),
        h * (0.88 + 0.02 * math.cos(a * 0.6 + 1.5)),
      ),
      w * 0.30,
      0.18,
    );
    // Premium gold - lower right (small accent).
    circle(
      AppTheme.premiumGold,
      Offset(w * 0.90, h * 0.78),
      w * 0.14,
      0.14,
    );
  }

  @override
  bool shouldRepaint(covariant _CirclesPainter oldDelegate) =>
      oldDelegate.t != t;
}

class _RailsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.gold.withValues(alpha: 0.18)
      ..strokeWidth = 1;

    // Two thin vertical accent lines near the left and right edges.
    canvas.drawLine(
        Offset(size.width * 0.08, 0), Offset(size.width * 0.08, size.height), paint);
    canvas.drawLine(
        Offset(size.width * 0.92, 0), Offset(size.width * 0.92, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
