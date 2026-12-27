import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/feed_item.dart';
import '../../providers/feed_provider.dart';
import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../utilities/constants.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/feed_item_card.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_badge.dart';

class MyFeedScreen extends ConsumerWidget {
  const MyFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(myFeedMetadataProvider);
    final itemsAsync = ref.watch(myFeedItemsProvider);
    final feedState = ref.watch(feedControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ElsewhereColors.lavender,
        foregroundColor: ElsewhereColors.textInverse,
        onPressed: () {
          final count = itemsAsync.valueOrNull?.length ?? 0;
          if (count >= AppConstants.maxFeedItems) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Your feed holds up to ${AppConstants.maxFeedItems} cards to stay curated.',
                ),
              ),
            );
            return;
          }
          context.push(RouteNames.editFeedItem);
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add card',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: feedAsync.when(
            loading: () => const LoadingShimmer(cardCount: 3),
            error: (e, _) => EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Could not load your feed',
              subtitle: e.toString(),
            ),
            data: (feed) {
              final items = itemsAsync.valueOrNull ?? const <FeedItem>[];
              final isPublished = feed?.isPublished ?? false;

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('My Feed', style: textTheme.displaySmall),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Preview as stranger',
                                icon: const Icon(Icons.visibility_outlined),
                                onPressed: () =>
                                    context.push(RouteNames.previewFeed),
                              ),
                              IconButton(
                                tooltip: 'Edit feed header',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    context.push(RouteNames.editFeedMeta),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            gradient: isPublished
                                ? ElsewhereColors.cardGlowGradient
                                : null,
                            borderColor: isPublished
                                ? ElsewhereColors.success.withValues(alpha: 0.4)
                                : ElsewhereColors.border,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    StatusBadge(
                                      label: isPublished ? 'READY' : 'DRAFT',
                                      color: isPublished
                                          ? ElsewhereColors.success
                                          : ElsewhereColors.warning,
                                      icon: isPublished
                                          ? Icons.check_circle_outline_rounded
                                          : Icons.edit_note_rounded,
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${items.length}/${AppConstants.maxFeedItems} cards',
                                      style: textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  feed?.title ?? 'Untitled world',
                                  style: textTheme.titleLarge,
                                ),
                                if (feed?.bio != null &&
                                    feed!.bio.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    feed.bio,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: ElsewhereColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size.fromHeight(
                                            44,
                                          ),
                                        ),
                                        onPressed: () => context.push(
                                          RouteNames.previewFeed,
                                        ),
                                        child: const Text('Preview'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size.fromHeight(
                                            44,
                                          ),
                                          backgroundColor: isPublished
                                              ? ElsewhereColors.surfaceElevated
                                              : ElsewhereColors.lavender,
                                          foregroundColor: isPublished
                                              ? ElsewhereColors.textPrimary
                                              : ElsewhereColors.textInverse,
                                        ),
                                        onPressed: feedState.isBusy
                                            ? null
                                            : () async {
                                                final ok = await ref
                                                    .read(
                                                      feedControllerProvider
                                                          .notifier,
                                                    )
                                                    .setPublished(!isPublished);
                                                if (!ok && context.mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        ref
                                                                .read(
                                                                  feedControllerProvider,
                                                                )
                                                                .error ??
                                                            'Could not update status.',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                        child: Text(
                                          isPublished
                                              ? 'Set draft'
                                              : 'Mark ready',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (items.length > 1) ...[
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.drag_indicator_rounded,
                                  size: 15,
                                  color: ElsewhereColors.textTertiary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Hold handle to reorder cards',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyStateView(
                        icon: Icons.auto_stories_outlined,
                        title: 'Build your slice of life',
                        subtitle:
                            'Add a note, meme URL, favourite song link, book, movie, local gem, or niche obsession. Strangers see cards in the exact order you arrange.',
                        ctaLabel: 'Add your first card',
                        onCta: () => context.push(RouteNames.editFeedItem),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                      sliver: SliverReorderableList(
                        itemCount: items.length,
                        onReorder: (oldIdx, newIdx) {
                          final updated = List<FeedItem>.from(items);
                          if (newIdx > oldIdx) newIdx -= 1;
                          final moved = updated.removeAt(oldIdx);
                          updated.insert(newIdx, moved);
                          ref
                              .read(feedControllerProvider.notifier)
                              .reorderItems(updated);
                        },
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Padding(
                            key: ValueKey(item.id),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: FeedItemCard(
                              item: item,
                              onTap: () => context.push(
                                RouteNames.editFeedItem,
                                extra: item,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Edit',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                      color: ElsewhereColors.textSecondary,
                                    ),
                                    onPressed: () => context.push(
                                      RouteNames.editFeedItem,
                                      extra: item,
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: ElsewhereColors.danger,
                                    ),
                                    onPressed: () =>
                                        _confirmDelete(context, ref, item),
                                  ),
                                  ReorderableDragStartListener(
                                    index: index,
                                    child: const Padding(
                                      padding: EdgeInsets.only(left: 4),
                                      child: Icon(
                                        Icons.drag_handle_rounded,
                                        color: ElsewhereColors.textTertiary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FeedItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this card?'),
        content: Text('“${item.title}” will be removed from your feed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: ElsewhereColors.danger,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(feedControllerProvider.notifier).deleteItem(item.id);
    }
  }
}
