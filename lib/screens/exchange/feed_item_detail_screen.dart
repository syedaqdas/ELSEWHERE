import 'package:flutter/material.dart';

import '../../routing/app_router.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_spacing.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/feed_item_card.dart';
import '../../widgets/report_sheet.dart';
import '../../widgets/status_badge.dart';

class FeedItemDetailScreen extends StatelessWidget {
  const FeedItemDetailScreen({super.key, required this.args});

  final FeedItemDetailArgs args;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('@${args.ownerUsername}'),
        actions: [
          if (args.isReadOnlyStranger)
            IconButton(
              tooltip: 'Report this card',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => showReportSheet(
                context,
                reportedUid: args.ownerUid,
                reportedUsername: args.ownerUsername,
                sessionId: args.sessionId,
                feedItemId: args.item.id,
                cycleId: args.cycleId,
              ),
            ),
        ],
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (args.isReadOnlyStranger) ...[
                  const StatusBadge(
                    label: 'Read-only · vanishes at 9:00 AM IST',
                    color: ElsewhereColors.lavender,
                    icon: Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: ElsewhereSpacing.md),
                ],
                FeedItemCard(item: args.item, showFullBody: true),
                const SizedBox(height: 18),
                if (args.isReadOnlyStranger)
                  Text(
                    'No replies, likes, or follows — just passing through someone else’s afternoon.',
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
