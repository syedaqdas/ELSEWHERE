import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';

/// Honest notice communicating that this release operates purely on-device.
class StandaloneModeBanner extends StatelessWidget {
  const StandaloneModeBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ElsewhereColors.violetWash,
        borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
        border: Border.all(
          color: ElsewhereColors.lavender.withValues(alpha: 0.32),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.offline_pin_outlined,
            color: ElsewhereColors.lavender,
            size: 19,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Standalone Local Edition',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: ElsewhereColors.lavenderSoft,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message ??
                      'Your profile and curated feed are stored strictly on this device. Real-user matching and daily stranger exchanges require a future online backend.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ElsewhereColors.textSecondary,
                    height: 1.45,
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
