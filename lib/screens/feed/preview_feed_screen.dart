import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/feed_provider.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_typography.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/feed_item_card.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';

class PreviewFeedScreen extends ConsumerWidget {
  const PreviewFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserStreamProvider).valueOrNull;
    final feed = ref.watch(myFeedMetadataProvider).valueOrNull;
    final items = ref.watch(myFeedItemsProvider).valueOrNull ?? const [];
    final busy = ref.watch(feedControllerProvider).isBusy;
    final textTheme = Theme.of(context).textTheme;
    final isPublished = feed?.isPublished ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Stranger preview')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    GlassCard(
                      gradient: ElsewhereColors.cardGlowGradient,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const StatusBadge(
                            label: 'PREVIEW · HOW YOUR FEED LOOKS',
                            color: ElsewhereColors.lavender,
                            icon: Icons.visibility_outlined,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            feed?.title ?? 'Untitled world',
                            style: textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '@${user?.username ?? 'anonymous'} · Age ${user?.age ?? 18}${feed?.regionHint != null && feed!.regionHint!.isNotEmpty ? ' · ${feed.regionHint}' : ''}',
                            style: ElsewhereTypography.mono(
                              size: 12,
                              color: ElsewhereColors.lavender,
                              letterSpacing: 0.2,
                            ),
                          ),
                          if (feed?.bio != null && feed!.bio.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(feed.bio, style: textTheme.bodyMedium),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            'Saved strictly on this device. Your birth date is never displayed.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (items.isEmpty)
                      const GlassCard(
                        child: Text(
                          'Add at least one card before marking your feed ready.',
                        ),
                      )
                    else
                      ...items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: FeedItemCard(item: item),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: PrimaryButton(
                  label: isPublished
                      ? 'Marked ready locally'
                      : 'Mark feed ready',
                  isLoading: busy,
                  icon: isPublished
                      ? Icons.check_circle_outline_rounded
                      : Icons.check_rounded,
                  onPressed: (isPublished || items.isEmpty)
                      ? null
                      : () async {
                          final ok = await ref
                              .read(feedControllerProvider.notifier)
                              .setPublished(true);
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Saved & marked ready locally on this device.',
                                ),
                              ),
                            );
                            context.pop();
                          }
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
