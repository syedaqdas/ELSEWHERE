import 'package:flutter/material.dart';

import '../models/feed_item.dart';
import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import '../utilities/url_helpers.dart';

class LinkPreviewTile extends StatelessWidget {
  const LinkPreviewTile({super.key, required this.url, this.isMusic = false});

  final String url;
  final bool isMusic;

  @override
  Widget build(BuildContext context) {
    final platform = UrlHelpers.platformLabel(url);
    final domain = UrlHelpers.extractDomain(url);
    final accent = isMusic
        ? ElsewhereColors.typeMusic
        : ElsewhereColors.lavender;

    return Material(
      color: ElsewhereColors.surfaceBlack,
      borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusSm),
      child: InkWell(
        onTap: () => UrlHelpers.openExternal(context, url),
        borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusSm),
            border: Border.all(color: ElsewhereColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isMusic
                      ? Icons.graphic_eq_rounded
                      : Icons.open_in_new_rounded,
                  color: accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      platform,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: ElsewhereColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      domain,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.north_east_rounded, size: 17, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

Color feedTypeColor(FeedItemType type) {
  switch (type) {
    case FeedItemType.text:
      return ElsewhereColors.typeText;
    case FeedItemType.meme:
      return ElsewhereColors.typeMeme;
    case FeedItemType.music:
      return ElsewhereColors.typeMusic;
    case FeedItemType.book:
      return ElsewhereColors.typeBook;
    case FeedItemType.movie:
      return ElsewhereColors.typeMovie;
    case FeedItemType.local:
      return ElsewhereColors.typeLocal;
    case FeedItemType.interest:
      return ElsewhereColors.typeInterest;
  }
}

IconData feedTypeIcon(FeedItemType type) {
  switch (type) {
    case FeedItemType.text:
      return Icons.notes_rounded;
    case FeedItemType.meme:
      return Icons.image_outlined;
    case FeedItemType.music:
      return Icons.music_note_rounded;
    case FeedItemType.book:
      return Icons.menu_book_rounded;
    case FeedItemType.movie:
      return Icons.movie_outlined;
    case FeedItemType.local:
      return Icons.place_outlined;
    case FeedItemType.interest:
      return Icons.auto_awesome_outlined;
  }
}
