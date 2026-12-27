import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import '../utilities/rotation_clock.dart';

class CountdownPill extends StatelessWidget {
  const CountdownPill({
    super.key,
    required this.remaining,
    required this.serverSynced,
    this.compact = false,
  });

  final Duration remaining;
  final bool serverSynced;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isUrgent = remaining.inMinutes < 30 && remaining > Duration.zero;
    final accent = isUrgent
        ? ElsewhereColors.warning
        : ElsewhereColors.lavender;
    final bg = isUrgent
        ? ElsewhereColors.warningWash
        : ElsewhereColors.violetWash;
    final formatted = RotationClock.formatCountdown(remaining);

    return Tooltip(
      message: serverSynced
          ? 'Synced to server time (9:00 AM IST)'
          : 'Device clock — IST 9:00 AM countdown (standalone mode)',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusPill),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: serverSynced ? accent : ElsewhereColors.textSecondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              formatted,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 6),
              Icon(
                serverSynced
                    ? Icons.schedule_rounded
                    : Icons.watch_later_outlined,
                size: 13,
                color: serverSynced ? accent : ElsewhereColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
