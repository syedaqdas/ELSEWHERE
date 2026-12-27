import 'dart:math';

import '../models/match_ticket.dart';
import '../utilities/constants.dart';

/// Pure deterministic matching candidate filter retained for unit-tested domain logic.
/// Standalone offline mode does NOT run simulated matching or fabricate strangers.
abstract final class MatchingSelector {
  static MatchTicket? selectCandidate({
    required String myUid,
    required int myAge,
    required String cycleId,
    required List<MatchTicket> candidates,
    required Set<String> blockedUids,
    required List<String> recentPartnerIds,
    bool allowRecentFallback = false,
    Random? random,
  }) {
    final avoidSet = recentPartnerIds
        .take(AppConstants.recentPartnerAvoidanceLimit)
        .toSet();

    final baseEligible = candidates.where((t) {
      if (t.uid == myUid) return false;
      if (t.status != MatchTicketStatus.waiting) return false;
      if (t.age != myAge) return false;
      if (t.cycleId != cycleId) return false;
      if (blockedUids.contains(t.uid)) return false;
      return true;
    }).toList();

    if (baseEligible.isEmpty) return null;

    final fresh = baseEligible.where((t) => !avoidSet.contains(t.uid)).toList();
    final pool = fresh.isNotEmpty
        ? fresh
        : (allowRecentFallback ? baseEligible : const <MatchTicket>[]);

    if (pool.isEmpty) return null;
    final rng = random ?? Random.secure();
    return pool[rng.nextInt(pool.length)];
  }
}
