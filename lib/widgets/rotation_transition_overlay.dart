import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_typography.dart';
import 'elsewhere_brand_mark.dart';

/// Full-screen eclipse transition shown briefly when the 9:00 AM IST rotation
/// opens a new 24-hour anonymous exchange window.
class RotationTransitionOverlay extends StatefulWidget {
  const RotationTransitionOverlay({
    super.key,
    required this.cycleLabel,
    required this.onComplete,
  });

  final String cycleLabel;
  final VoidCallback onComplete;

  @override
  State<RotationTransitionOverlay> createState() =>
      _RotationTransitionOverlayState();
}

class _RotationTransitionOverlayState extends State<RotationTransitionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final v = _controller.value;
        final opacity = v < 0.15 ? v / 0.15 : (v > 0.8 ? (1.0 - v) / 0.2 : 1.0);
        final phaseTwo = v > 0.48;
        return IgnorePointer(
          ignoring: opacity < 0.05,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Container(
              color: ElsewhereColors.surfaceBlack.withValues(alpha: 0.96),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ElsewhereBrandMark(size: 92, animate: true),
                    const SizedBox(height: 28),
                    Text(
                      '09:00 IST ROTATION',
                      style: ElsewhereTypography.mono(
                        size: 12,
                        color: ElsewhereColors.lavender,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        phaseTwo
                            ? 'Opening today’s exchange'
                            : 'Closing yesterday’s window',
                        key: ValueKey(phaseTwo),
                        style: textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.cycleLabel,
                      style: textTheme.bodyMedium?.copyWith(
                        color: ElsewhereColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
