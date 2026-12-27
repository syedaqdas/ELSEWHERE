import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';

/// Deep charcoal atmospheric background with restrained violet glow.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({super.key, required this.child, this.intense = false});

  final Widget child;
  final bool intense;

  @override
  Widget build(BuildContext context) {
    final alpha = intense ? 0.18 : 0.09;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ElsewhereColors.background,
        gradient: RadialGradient(
          center: const Alignment(-0.75, -0.88),
          radius: 1.15,
          colors: [
            ElsewhereColors.violet.withValues(alpha: alpha),
            ElsewhereColors.background,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.88, 0.85),
                  radius: 1.0,
                  colors: [
                    ElsewhereColors.lavender.withValues(alpha: alpha * 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
