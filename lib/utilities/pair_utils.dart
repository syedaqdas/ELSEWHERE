/// Canonical ordering helpers so pairs, blocks, and daily sessions are
/// deterministic and immune to duplicate creation by both users simultaneously.
abstract final class PairUtils {
  /// Returns `(minUid, maxUid)` ordered lexicographically.
  static (String, String) orderedPair(String uidA, String uidB) {
    if (uidA == uidB) {
      throw ArgumentError('A user cannot be paired with themselves.');
    }
    return uidA.compareTo(uidB) < 0 ? (uidA, uidB) : (uidB, uidA);
  }

  /// Canonical block document ID shared symmetrically by both users.
  static String blockPairId(String uidA, String uidB) {
    final (a, b) = orderedPair(uidA, uidB);
    return '${a}_$b';
  }

  /// Canonical session document ID for a cycle + pair.
  static String sessionId({
    required String cycleId,
    required String uidA,
    required String uidB,
  }) {
    final (a, b) = orderedPair(uidA, uidB);
    return '${cycleId}_${a}_$b';
  }

  /// Firestore collection bucket name for an exact integer age cohort.
  static String ageBucketId(int age) => 'age_$age';
}
