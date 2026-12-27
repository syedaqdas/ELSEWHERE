import 'package:flutter/material.dart';

import '../models/feed_item.dart';
import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import '../utilities/url_helpers.dart';
import 'glass_card.dart';
import 'link_preview_tile.dart';

class FeedItemCard extends StatelessWidget {
  const FeedItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.trailing,
    this.showFullBody = false,
  });

  final FeedItem item;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showFullBody;

  @override
  Widget build(BuildContext context) {
    final accent = feedTypeColor(item.type);
    final icon = feedTypeIcon(item.type);
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      borderColor: ElsewhereColors.border,
      backgroundColor: ElsewhereColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(
                    ElsewhereSpacing.radiusPill,
                  ),
                  border: Border.all(color: accent.withValues(alpha: 0.28)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 13, color: accent),
                    const SizedBox(width: 5),
                    Text(
                      item.type.label.toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.tag != null && item.tag!.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '#${item.tag!.trim()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: ElsewhereColors.textTertiary,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.title,
            style: textTheme.titleLarge?.copyWith(
              color: ElsewhereColors.textPrimary,
              height: 1.25,
            ),
          ),
          if (item.imageUrl != null && item.imageUrl!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _ExternalImageFrame(url: item.imageUrl!),
          ],
          if (item.body.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.body,
              maxLines: showFullBody ? null : 5,
              overflow: showFullBody ? null : TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                color: ElsewhereColors.textSecondary,
                height: 1.55,
              ),
            ),
          ],
          if (item.linkUrl != null && item.linkUrl!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            LinkPreviewTile(
              url: item.linkUrl!,
              isMusic:
                  item.type == FeedItemType.music ||
                  UrlHelpers.isMusicPlatform(item.linkUrl!),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExternalImageFrame extends StatelessWidget {
  const _ExternalImageFrame({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          color: ElsewhereColors.surfaceBlack,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, _, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.broken_image_outlined,
                      color: ElsewhereColors.textTertiary,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Could not load image URL',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
