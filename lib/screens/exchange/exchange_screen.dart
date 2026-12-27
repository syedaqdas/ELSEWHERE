import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/exchange_provider.dart';
import '../../providers/feed_provider.dart';
import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_spacing.dart';
import '../../theme/elsewhere_typography.dart';
import '../../utilities/constants.dart';
import '../../utilities/rotation_clock.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/countdown_pill.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';

class ExchangeScreen extends ConsumerWidget {
  const ExchangeScreen({super.key, required this.onJumpToMyFeed});

  final VoidCallback onJumpToMyFeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exchange = ref.watch(exchangeControllerProvider);
    final nowUtc =
        ref.watch(deviceNowStreamProvider).valueOrNull ??
        DateTime.now().toUtc();
    final user = ref.watch(appUserStreamProvider).valueOrNull;
    final feed = ref.watch(myFeedMetadataProvider).valueOrNull;
    final items = ref.watch(myFeedItemsProvider).valueOrNull ?? const [];
    final remaining = exchange.cycle.remainingAt(nowUtc);
    final progress = exchange.cycle.progressAt(nowUtc);
    final isReady = (feed?.isPublished ?? false) && items.isNotEmpty;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ELSEWHERE',
                          style: ElsewhereTypography.wordmark(
                            size: 13,
                            letterSpacing: 3.2,
                            color: ElsewhereColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          RotationClock.formatFriendlyCycleDate(
                            exchange.cycle.cycleId,
                          ),
                          style: textTheme.headlineSmall,
                        ),
                      ],
                    ),
                    const Spacer(),
                    CountdownPill(remaining: remaining, serverSynced: false),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 2.5,
                    backgroundColor: ElsewhereColors.surfaceElevated,
                    color: ElsewhereColors.violet,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  children: [
                    GlassCard(
                      gradient: ElsewhereColors.cardGlowGradient,
                      borderColor: ElsewhereColors.violet.withValues(
                        alpha: 0.35,
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const StatusBadge(
                            label: 'STANDALONE LOCAL EDITION',
                            color: ElsewhereColors.lavender,
                            icon: Icons.offline_pin_outlined,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Live stranger exchanges are offline',
                            style: textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Real-user pairing, cross-device feed sharing, and server-verified 9:00 AM IST rotations require a future online backend. This release does not connect to other users or simulate fake strangers.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: ElsewhereColors.textSecondary,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: ElsewhereColors.surfaceBlack,
                              borderRadius: BorderRadius.circular(
                                ElsewhereSpacing.radiusSm,
                              ),
                              border: Border.all(color: ElsewhereColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.watch_later_outlined,
                                  size: 15,
                                  color: ElsewhereColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Countdown uses device clock · ${RotationClock.formatCycleWindow(exchange.cycle)}',
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Your local feed',
                                style: textTheme.titleLarge,
                              ),
                              const Spacer(),
                              StatusBadge(
                                label: isReady ? 'READY' : 'DRAFT',
                                color: isReady
                                    ? ElsewhereColors.success
                                    : ElsewhereColors.warning,
                                icon: isReady
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.edit_note_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '@${user?.username ?? 'anonymous'} · Age ${user?.age ?? '—'} · ${items.length}/${AppConstants.maxFeedItems} cards saved locally',
                            style: ElsewhereTypography.mono(
                              size: 12,
                              color: ElsewhereColors.lavender,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isReady
                                ? 'Your curated world is marked ready on this device. It will stay saved across restarts and remain private until online exchanges launch.'
                                : 'Add notes, music links, meme URLs, books, movies, or local gems and mark your feed ready.',
                            style: textTheme.bodySmall?.copyWith(
                              color: ElsewhereColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: items.isEmpty
                                ? 'Curate your first card'
                                : 'Open My Feed',
                            icon: Icons.layers_outlined,
                            onPressed: onJumpToMyFeed,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () =>
                                  context.push(RouteNames.previewFeed),
                              child: const Text('Preview as stranger'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How daily exchanges will work',
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),
                          const _StepRow(
                            number: '01',
                            title: 'Curate locally today',
                            body:
                                'Build a quiet, ordered snapshot of what you are listening to, reading, watching, and noticing.',
                          ),
                          const SizedBox(height: 12),
                          const _StepRow(
                            number: '02',
                            title: 'Pair at 9:00 AM IST',
                            body:
                                'With a future online backend, you swap feeds for 24 hours with a stranger of your exact same age.',
                          ),
                          const SizedBox(height: 12),
                          const _StepRow(
                            number: '03',
                            title: 'Read-only, then rotate',
                            body:
                                'No messaging, comments, followers, or identity reveal. Access closes automatically at the next cycle.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: ElsewhereColors.violetWash,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: ElsewhereTypography.mono(
              size: 11,
              color: ElsewhereColors.lavender,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 3),
              Text(body, style: textTheme.bodySmall?.copyWith(height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
