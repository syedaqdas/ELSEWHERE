import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import 'primary_button.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCta,
    this.secondaryWidget,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final Widget? secondaryWidget;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: ElsewhereColors.violetWash,
                borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusLg),
                border: Border.all(
                  color: ElsewhereColors.lavender.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(icon, size: 30, color: ElsewhereColors.lavender),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
            if (secondaryWidget != null) ...[
              const SizedBox(height: 18),
              secondaryWidget!,
            ],
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: PrimaryButton(label: ctaLabel!, onPressed: onCta),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
