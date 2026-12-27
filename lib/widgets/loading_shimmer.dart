import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';

class LoadingShimmer extends StatefulWidget {
  const LoadingShimmer({super.key, this.cardCount = 3});

  final int cardCount;

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final cardColor = Color.lerp(
          ElsewhereColors.surface,
          ElsewhereColors.surfaceElevated,
          t * 0.7,
        )!;
        final barColor = Color.lerp(
          ElsewhereColors.surfaceElevated,
          ElsewhereColors.surfaceOverlay,
          t,
        )!;
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.cardCount,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (_, _) => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusLg),
              border: Border.all(color: ElsewhereColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(barColor, width: 72, height: 18),
                const SizedBox(height: 14),
                _bar(barColor, width: double.infinity, height: 18),
                const SizedBox(height: 10),
                _bar(barColor, width: 220, height: 13),
                const SizedBox(height: 8),
                _bar(barColor, width: 170, height: 13),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bar(Color color, {required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
