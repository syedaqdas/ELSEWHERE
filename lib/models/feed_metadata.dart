import 'app_user.dart';

/// Anonymous metadata header for a user's curated 24-hour feed.
class FeedMetadata {
  const FeedMetadata({
    required this.ownerUid,
    required this.ownerUsername,
    required this.ownerAge,
    required this.title,
    required this.bio,
    required this.moodTag,
    required this.isPublished,
    required this.itemCount,
    required this.updatedAt,
    this.regionHint,
    this.interests = const [],
    this.publishedAt,
  });

  final String ownerUid;
  final String ownerUsername;
  final int ownerAge;
  final String title;
  final String bio;
  final String moodTag;
  final String? regionHint;
  final List<String> interests;
  final bool isPublished;
  final int itemCount;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  FeedMetadata copyWith({
    String? ownerUsername,
    int? ownerAge,
    String? title,
    String? bio,
    String? moodTag,
    String? regionHint,
    bool clearRegionHint = false,
    List<String>? interests,
    bool? isPublished,
    int? itemCount,
    DateTime? updatedAt,
    DateTime? publishedAt,
    bool clearPublishedAt = false,
  }) {
    return FeedMetadata(
      ownerUid: ownerUid,
      ownerUsername: ownerUsername ?? this.ownerUsername,
      ownerAge: ownerAge ?? this.ownerAge,
      title: title ?? this.title,
      bio: bio ?? this.bio,
      moodTag: moodTag ?? this.moodTag,
      regionHint: clearRegionHint ? null : (regionHint ?? this.regionHint),
      interests: interests ?? this.interests,
      isPublished: isPublished ?? this.isPublished,
      itemCount: itemCount ?? this.itemCount,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: clearPublishedAt ? null : (publishedAt ?? this.publishedAt),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'ownerUsername': ownerUsername,
      'ownerAge': ownerAge,
      'title': title,
      'bio': bio,
      'moodTag': moodTag,
      'regionHint': regionHint,
      'interests': interests,
      'isPublished': isPublished,
      'itemCount': itemCount,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'publishedAt': publishedAt?.toUtc().toIso8601String(),
    };
  }

  factory FeedMetadata.fromMap(Map<String, dynamic> map) {
    return FeedMetadata(
      ownerUid: map['ownerUid'] as String? ?? '',
      ownerUsername: map['ownerUsername'] as String? ?? '',
      ownerAge: (map['ownerAge'] as num?)?.toInt() ?? 18,
      title: map['title'] as String? ?? 'Untitled world',
      bio: map['bio'] as String? ?? '',
      moodTag: map['moodTag'] as String? ?? 'Curious',
      regionHint: map['regionHint'] as String?,
      interests: List<String>.from(map['interests'] as List? ?? const []),
      isPublished: map['isPublished'] as bool? ?? false,
      itemCount: (map['itemCount'] as num?)?.toInt() ?? 0,
      updatedAt: parseTimestamp(map['updatedAt']) ?? DateTime.now().toUtc(),
      publishedAt: parseTimestamp(map['publishedAt']),
    );
  }
}
