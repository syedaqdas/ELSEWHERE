import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import 'primary_button.dart';

/// In standalone offline mode, reporting is intentionally disabled rather than
/// pretending to submit reports to a non-existent moderation server.
Future<void> showReportSheet(
  BuildContext context, {
  required String reportedUid,
  required String reportedUsername,
  String? sessionId,
  String? feedItemId,
  String? cycleId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ElsewhereColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Reporting requires online mode',
            style: Theme.of(ctx).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'No cloud moderation backend is connected in this standalone release, so no stranger content is received and no reports are sent.',
            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: ElsewhereSpacing.lg),
          PrimaryButton(
            label: 'Got it',
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    ),
  );
}
