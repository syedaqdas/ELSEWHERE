import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';

/// Custom geometric ELSEWHERE mark:
/// two overlapping vertical feed windows bridged by a delicate lavender meridian arc.
class ElsewhereBrandMark extends StatelessWidget {
  const ElsewhereBrandMark({super.key, this.size = 64, this.animate = false});

  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _ElsewhereMarkPainter(progress: 1.0)),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _ElsewhereMarkPainter(progress: value)),
        );
      },
    );
  }
}

class _ElsewhereMarkPainter extends CustomPainter {
  _ElsewhereMarkPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Subtle atmospheric radial aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          ElsewhereColors.violet.withValues(alpha: 0.24 * progress),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.56));
    canvas.drawCircle(center, w * 0.56, auraPaint);

    // Offset slide for subtle exchange reveal animation
    final shift = (1.0 - progress) * w * 0.06;
    final strokeW = math.max(1.8, w * 0.045);

    // Left window (your world)
    final leftRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14 - shift, h * 0.17, w * 0.44, h * 0.58),
      Radius.circular(w * 0.13),
    );
    final leftFill = Paint()
      ..color = ElsewhereColors.surfaceBlack.withValues(alpha: 0.92);
    final leftStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ElsewhereColors.lavender.withValues(alpha: 0.95 * progress),
          ElsewhereColors.violet.withValues(alpha: 0.35 * progress),
        ],
      ).createShader(leftRect.outerRect);
    canvas.drawRRect(leftRect, leftFill);
    canvas.drawRRect(leftRect, leftStroke);

    // Right window (stranger's world)
    final rightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.42 + shift, h * 0.25, w * 0.44, h * 0.58),
      Radius.circular(w * 0.13),
    );
    final rightFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ElsewhereColors.violetWash.withValues(alpha: 0.95),
          const Color(0xFF101016).withValues(alpha: 0.95),
        ],
      ).createShader(rightRect.outerRect);
    final rightStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          ElsewhereColors.lavenderSoft.withValues(alpha: progress),
          ElsewhereColors.violet.withValues(alpha: 0.72 * progress),
        ],
      ).createShader(rightRect.outerRect);
    canvas.drawRRect(rightRect, rightFill);
    canvas.drawRRect(rightRect, rightStroke);

    // Intersection meridian highlight pill (symbolizing 24h overlap)
    final overlapCenter = Offset(w * 0.50, h * 0.50);
    final dotPaint = Paint()
      ..color = ElsewhereColors.lavenderSoft.withValues(alpha: progress);
    canvas.drawCircle(overlapCenter, w * 0.052 * progress, dotPaint);

    // Delicate orbital ring arc around the overlap
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.022)
      ..strokeCap = StrokeCap.round
      ..color = ElsewhereColors.lavender.withValues(alpha: 0.55 * progress);
    canvas.drawArc(
      Rect.fromCircle(center: overlapCenter, radius: w * 0.135),
      -math.pi * 0.65,
      math.pi * 0.9 * progress,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: overlapCenter, radius: w * 0.135),
      math.pi * 0.35,
      math.pi * 0.9 * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ElsewhereMarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
