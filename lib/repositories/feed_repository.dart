import 'dart:async';

import 'package:uuid/uuid.dart';

import '../models/feed_item.dart';
import '../models/feed_metadata.dart';
import '../services/local_preferences_service.dart';
import '../utilities/constants.dart';

abstract class FeedRepository {
  Stream<FeedMetadata?> watchFeedMetadata();
  Future<FeedMetadata?> fetchFeedMetadata();
  Stream<List<FeedItem>> watchFeedItems();
  Future<List<FeedItem>> fetchFeedItems();

  Future<void> updateFeedMetadata({
    required String title,
    required String bio,
    required String moodTag,
    String? regionHint,
    String? ownerUsername,
    int? ownerAge,
    List<String>? interests,
  });

  Future<FeedItem> addItem({
    required String ownerUid,
    required FeedItemType type,
    required String title,
    required String body,
    String? imageUrl,
    String? linkUrl,
    String? tag,
  });

  Future<void> updateItem(FeedItem item);

  Future<void> deleteItem(String itemId);

  Future<void> reorderItems(List<FeedItem> orderedItems);

  Future<void> setPublished(bool isPublished);

  void refreshFromStorage();

  void dispose();
}

class LocalFeedRepository implements FeedRepository {
  LocalFeedRepository(this._prefs) {
    _metaController = StreamController<FeedMetadata?>.broadcast(
      onListen: () => _metaController.add(_readMeta()),
    );
    _itemsController = StreamController<List<FeedItem>>.broadcast(
      onListen: () => _itemsController.add(_readItems()),
    );
  }

  final LocalPreferencesService _prefs;
  static const _uuid = Uuid();
  late final StreamController<FeedMetadata?> _metaController;
  late final StreamController<List<FeedItem>> _itemsController;

  FeedMetadata? _readMeta() {
    final map = _prefs.feedMetaMap;
    if (map == null) return null;
    return FeedMetadata.fromMap(map);
  }

  List<FeedItem> _readItems() {
    final list = _prefs.feedItemsList.map((m) => FeedItem.fromMap(m)).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  Future<void> _saveMeta(FeedMetadata meta) async {
    await _prefs.saveFeedMetaMap(meta.toMap());
    if (!_metaController.isClosed) _metaController.add(meta);
  }

  Future<void> _saveItems(List<FeedItem> items) async {
    final normalized = [
      for (int i = 0; i < items.length; i++) items[i].copyWith(orderIndex: i),
    ];
    await _prefs.saveFeedItemsList(normalized.map((e) => e.toMap()).toList());
    if (!_itemsController.isClosed) _itemsController.add(normalized);
  }

  @override
  void refreshFromStorage() {
    if (!_metaController.isClosed) _metaController.add(_readMeta());
    if (!_itemsController.isClosed) _itemsController.add(_readItems());
  }

  @override
  Stream<FeedMetadata?> watchFeedMetadata() async* {
    yield _readMeta();
    yield* _metaController.stream;
  }

  @override
  Future<FeedMetadata?> fetchFeedMetadata() async => _readMeta();

  @override
  Stream<List<FeedItem>> watchFeedItems() async* {
    yield _readItems();
    yield* _itemsController.stream;
  }

  @override
  Future<List<FeedItem>> fetchFeedItems() async => _readItems();

  @override
  Future<void> updateFeedMetadata({
    required String title,
    required String bio,
    required String moodTag,
    String? regionHint,
    String? ownerUsername,
    int? ownerAge,
    List<String>? interests,
  }) async {
    final existing = _readMeta();
    if (existing == null) {
      throw StateError('Local feed has not been initialized yet.');
    }
    final cleanRegion = regionHint?.trim();
    final updated = existing.copyWith(
      ownerUsername: ownerUsername ?? existing.ownerUsername,
      ownerAge: ownerAge ?? existing.ownerAge,
      interests: interests ?? existing.interests,
      title: title.trim(),
      bio: bio.trim(),
      moodTag: moodTag,
      regionHint: (cleanRegion == null || cleanRegion.isEmpty)
          ? null
          : cleanRegion,
      clearRegionHint: cleanRegion == null || cleanRegion.isEmpty,
      updatedAt: DateTime.now().toUtc(),
    );
    await _saveMeta(updated);
  }

  @override
  Future<FeedItem> addItem({
    required String ownerUid,
    required FeedItemType type,
    required String title,
    required String body,
    String? imageUrl,
    String? linkUrl,
    String? tag,
  }) async {
    final current = _readItems();
    if (current.length >= AppConstants.maxFeedItems) {
      throw StateError(
        'Your feed holds up to ${AppConstants.maxFeedItems} cards to stay curated.',
      );
    }

    final now = DateTime.now().toUtc();
    final cleanImage = imageUrl?.trim();
    final cleanLink = linkUrl?.trim();
    final cleanTag = tag?.trim();

    final item = FeedItem(
      id: _uuid.v4(),
      ownerUid: ownerUid,
      type: type,
      title: title.trim(),
      body: body.trim(),
      imageUrl: (cleanImage == null || cleanImage.isEmpty) ? null : cleanImage,
      linkUrl: (cleanLink == null || cleanLink.isEmpty) ? null : cleanLink,
      tag: (cleanTag == null || cleanTag.isEmpty) ? null : cleanTag,
      orderIndex: current.length,
      createdAt: now,
      updatedAt: now,
    );

    final updatedList = [...current, item];
    await _saveItems(updatedList);

    final meta = _readMeta();
    if (meta != null) {
      await _saveMeta(
        meta.copyWith(itemCount: updatedList.length, updatedAt: now),
      );
    }
    return item;
  }

  @override
  Future<void> updateItem(FeedItem item) async {
    final current = _readItems();
    final idx = current.indexWhere((e) => e.id == item.id);
    if (idx == -1) {
      throw StateError('That card no longer exists.');
    }
    final cleanImage = item.imageUrl?.trim();
    final cleanLink = item.linkUrl?.trim();
    final cleanTag = item.tag?.trim();
    final now = DateTime.now().toUtc();

    final updated = item.copyWith(
      title: item.title.trim(),
      body: item.body.trim(),
      imageUrl: (cleanImage == null || cleanImage.isEmpty) ? null : cleanImage,
      clearImageUrl: cleanImage == null || cleanImage.isEmpty,
      linkUrl: (cleanLink == null || cleanLink.isEmpty) ? null : cleanLink,
      clearLinkUrl: cleanLink == null || cleanLink.isEmpty,
      tag: (cleanTag == null || cleanTag.isEmpty) ? null : cleanTag,
      clearTag: cleanTag == null || cleanTag.isEmpty,
      updatedAt: now,
    );

    final updatedList = [...current]..[idx] = updated;
    await _saveItems(updatedList);

    final meta = _readMeta();
    if (meta != null) {
      await _saveMeta(meta.copyWith(updatedAt: now));
    }
  }

  @override
  Future<void> deleteItem(String itemId) async {
    final current = _readItems();
    final updatedList = current.where((e) => e.id != itemId).toList();
    final now = DateTime.now().toUtc();
    await _saveItems(updatedList);

    final meta = _readMeta();
    if (meta != null) {
      await _saveMeta(
        meta.copyWith(
          itemCount: updatedList.length,
          isPublished: updatedList.isEmpty ? false : meta.isPublished,
          clearPublishedAt: updatedList.isEmpty,
          updatedAt: now,
        ),
      );
    }
  }

  @override
  Future<void> reorderItems(List<FeedItem> orderedItems) async {
    await _saveItems(orderedItems);
    final meta = _readMeta();
    if (meta != null) {
      await _saveMeta(meta.copyWith(updatedAt: DateTime.now().toUtc()));
    }
  }

  @override
  Future<void> setPublished(bool isPublished) async {
    final items = _readItems();
    if (isPublished && items.isEmpty) {
      throw StateError('Add at least one card before marking your feed ready.');
    }
    final meta = _readMeta();
    if (meta == null) {
      throw StateError('Local feed has not been initialized yet.');
    }
    final now = DateTime.now().toUtc();
    await _saveMeta(
      meta.copyWith(
        isPublished: isPublished,
        itemCount: items.length,
        publishedAt: isPublished ? now : null,
        clearPublishedAt: !isPublished,
        updatedAt: now,
      ),
    );
  }

  @override
  void dispose() {
    _metaController.close();
    _itemsController.close();
  }
}
