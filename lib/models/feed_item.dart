import 'app_user.dart';

enum FeedItemType {
  text,
  meme,
  music,
  book,
  movie,
  local,
  interest;

  String get label {
    switch (this) {
      case FeedItemType.text:
        return 'Note';
      case FeedItemType.meme:
        return 'Meme';
      case FeedItemType.music:
        return 'Music';
      case FeedItemType.book:
        return 'Book';
      case FeedItemType.movie:
        return 'Movie';
      case FeedItemType.local:
        return 'Local Gem';
      case FeedItemType.interest:
        return 'Interest';
    }
  }

  String get description {
    switch (this) {
      case FeedItemType.text:
        return 'A thought, journal snippet, or hot take';
      case FeedItemType.meme:
        return 'An external https:// image URL that sums you up';
      case FeedItemType.music:
        return 'A song, album, or playlist link you repeat';
      case FeedItemType.book:
        return 'A book, essay, or line stuck in your head';
      case FeedItemType.movie:
        return 'A film or series worth a stranger’s evening';
      case FeedItemType.local:
        return 'A cafe, alley, sunset, or ritual where you live';
      case FeedItemType.interest:
        return 'A niche obsession or rabbit hole';
    }
  }

  static FeedItemType fromString(String? value) {
    return FeedItemType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FeedItemType.text,
    );
  }
}

class FeedItem {
  const FeedItem({
    required this.id,
    required this.ownerUid,
    required this.type,
    required this.title,
    required this.body,
    required this.orderIndex,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.linkUrl,
    this.tag,
  });

  final String id;
  final String ownerUid;
  final FeedItemType type;
  final String title;
  final String body;
  final String? imageUrl;
  final String? linkUrl;
  final String? tag;
  final int orderIndex;
  final DateTime createdAt;
  final DateTime updatedAt;

  FeedItem copyWith({
    FeedItemType? type,
    String? title,
    String? body,
    String? imageUrl,
    bool clearImageUrl = false,
    String? linkUrl,
    bool clearLinkUrl = false,
    String? tag,
    bool clearTag = false,
    int? orderIndex,
    DateTime? updatedAt,
  }) {
    return FeedItem(
      id: id,
      ownerUid: ownerUid,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      linkUrl: clearLinkUrl ? null : (linkUrl ?? this.linkUrl),
      tag: clearTag ? null : (tag ?? this.tag),
      orderIndex: orderIndex ?? this.orderIndex,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerUid': ownerUid,
      'type': type.name,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'linkUrl': linkUrl,
      'tag': tag,
      'orderIndex': orderIndex,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory FeedItem.fromMap(Map<String, dynamic> map, {String? fallbackId}) {
    return FeedItem(
      id: (map['id'] as String?)?.isNotEmpty == true
          ? map['id'] as String
          : (fallbackId ?? ''),
      ownerUid: map['ownerUid'] as String? ?? '',
      type: FeedItemType.fromString(map['type'] as String?),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      linkUrl: map['linkUrl'] as String?,
      tag: map['tag'] as String?,
      orderIndex: (map['orderIndex'] as num?)?.toInt() ?? 0,
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: parseTimestamp(map['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }
}
