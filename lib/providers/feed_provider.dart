import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/feed_item.dart';
import '../models/feed_metadata.dart';
import '../utilities/error_mapper.dart';
import 'auth_provider.dart';
import 'service_providers.dart';

final myFeedMetadataProvider = StreamProvider<FeedMetadata?>((ref) {
  return ref.watch(feedRepositoryProvider).watchFeedMetadata();
});

final myFeedItemsProvider = StreamProvider<List<FeedItem>>((ref) {
  return ref.watch(feedRepositoryProvider).watchFeedItems();
});

class FeedActionState {
  const FeedActionState({this.isBusy = false, this.error});
  final bool isBusy;
  final String? error;
}

class FeedController extends StateNotifier<FeedActionState> {
  FeedController(this._ref) : super(const FeedActionState());

  final Ref _ref;

  Future<void> _syncUserCounts() async {
    final feedRepo = _ref.read(feedRepositoryProvider);
    final meta = await feedRepo.fetchFeedMetadata();
    final items = await feedRepo.fetchFeedItems();
    await _ref
        .read(userRepositoryProvider)
        .syncFeedSummary(
          feedPublished: meta?.isPublished ?? false,
          itemCount: items.length,
        );
  }

  Future<bool> updateMetadata({
    required String title,
    required String bio,
    required String moodTag,
    String? regionHint,
  }) async {
    state = const FeedActionState(isBusy: true);
    try {
      await _ref
          .read(feedRepositoryProvider)
          .updateFeedMetadata(
            title: title,
            bio: bio,
            moodTag: moodTag,
            regionHint: regionHint,
          );
      state = const FeedActionState();
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> addItem({
    required FeedItemType type,
    required String title,
    required String body,
    String? imageUrl,
    String? linkUrl,
    String? tag,
  }) async {
    final user = _ref.read(appUserStreamProvider).valueOrNull;
    if (user == null) {
      state = const FeedActionState(error: 'Complete local setup first.');
      return false;
    }

    state = const FeedActionState(isBusy: true);
    try {
      await _ref
          .read(feedRepositoryProvider)
          .addItem(
            ownerUid: user.uid,
            type: type,
            title: title,
            body: body,
            imageUrl: imageUrl,
            linkUrl: linkUrl,
            tag: tag,
          );
      await _syncUserCounts();
      state = const FeedActionState();
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> updateItem(FeedItem item) async {
    state = const FeedActionState(isBusy: true);
    try {
      await _ref.read(feedRepositoryProvider).updateItem(item);
      state = const FeedActionState();
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> deleteItem(String itemId) async {
    state = const FeedActionState(isBusy: true);
    try {
      await _ref.read(feedRepositoryProvider).deleteItem(itemId);
      await _syncUserCounts();
      state = const FeedActionState();
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> reorderItems(List<FeedItem> reordered) async {
    try {
      await _ref.read(feedRepositoryProvider).reorderItems(reordered);
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> setPublished(bool isPublished) async {
    state = const FeedActionState(isBusy: true);
    try {
      await _ref.read(feedRepositoryProvider).setPublished(isPublished);
      await _syncUserCounts();
      state = const FeedActionState();
      return true;
    } catch (e) {
      state = FeedActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }
}

final feedControllerProvider =
    StateNotifierProvider<FeedController, FeedActionState>((ref) {
      return FeedController(ref);
    });
