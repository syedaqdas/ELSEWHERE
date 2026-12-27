import '../utilities/rotation_clock.dart';
import 'active_pair.dart';
import 'feed_item.dart';
import 'feed_metadata.dart';

enum ExchangeStatus {
  loading,
  standaloneOffline,
  needsFeedPublish,
  matchingPaused,
  waitingForPartner,
  matched,
  expired,
  blocked,
  error,
}

class ExchangeSnapshot {
  const ExchangeSnapshot({
    required this.status,
    required this.cycle,
    required this.serverTimeSynced,
    this.activePair,
    this.partnerFeed,
    this.partnerItems = const [],
    this.message,
    this.waitingPoolCount,
    this.isOffline = true,
  });

  final ExchangeStatus status;
  final ExchangeCycle cycle;
  final bool serverTimeSynced;
  final ActivePair? activePair;
  final FeedMetadata? partnerFeed;
  final List<FeedItem> partnerItems;
  final String? message;
  final int? waitingPoolCount;
  final bool isOffline;

  ExchangeSnapshot copyWith({
    ExchangeStatus? status,
    ExchangeCycle? cycle,
    bool? serverTimeSynced,
    ActivePair? activePair,
    FeedMetadata? partnerFeed,
    List<FeedItem>? partnerItems,
    String? message,
    int? waitingPoolCount,
    bool? isOffline,
  }) {
    return ExchangeSnapshot(
      status: status ?? this.status,
      cycle: cycle ?? this.cycle,
      serverTimeSynced: serverTimeSynced ?? this.serverTimeSynced,
      activePair: activePair ?? this.activePair,
      partnerFeed: partnerFeed ?? this.partnerFeed,
      partnerItems: partnerItems ?? this.partnerItems,
      message: message ?? this.message,
      waitingPoolCount: waitingPoolCount ?? this.waitingPoolCount,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
