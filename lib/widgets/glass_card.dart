import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = ElsewhereSpacing.cardPadding,
    this.margin,
    this.borderColor,
    this.backgroundColor,
    this.gradient,
    this.onTap,
    this.radius = ElsewhereSpacing.radiusLg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? borderColor;
  final Color? backgroundColor;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null
            ? (backgroundColor ?? ElsewhereColors.surface)
            : null,
        gradient: gradient,
        borderRadius: br,
        border: Border.all(
          color: borderColor ?? ElsewhereColors.border,
          width: 1,
        ),
      ),
      child: child,
    );

    if (onTap == null) {
      return margin == null ? inner : Padding(padding: margin!, child: inner);
    }

    final clickable = Material(
      color: Colors.transparent,
      borderRadius: br,
      child: InkWell(
        onTap: onTap,
        borderRadius: br,
        splashColor: ElsewhereColors.violetGlow,
        highlightColor: const Color(0x0FBAB1F7),
        child: inner,
      ),
    );

    return margin == null
        ? clickable
        : Padding(padding: margin!, child: clickable);
  }
}
