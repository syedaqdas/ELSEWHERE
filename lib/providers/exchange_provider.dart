import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/exchange_state.dart';
import '../utilities/rotation_clock.dart';
import 'service_providers.dart';

/// Emits device-local UTC time every second to display the 9:00 AM IST window countdown.
final deviceNowStreamProvider = StreamProvider<DateTime>((ref) async* {
  final svc = ref.watch(serverTimeServiceProvider);
  yield svc.nowUtc();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => svc.nowUtc());
});

class RotationTransitionEvent {
  const RotationTransitionEvent({required this.cycleId});

  final String cycleId;
}

class ExchangeController extends StateNotifier<ExchangeSnapshot> {
  ExchangeController(this._ref)
    : super(
        ExchangeSnapshot(
          status: ExchangeStatus.standaloneOffline,
          cycle: RotationClock.cycleFor(DateTime.now().toUtc()),
          serverTimeSynced: false,
          isOffline: true,
          message:
              'Live stranger pairing requires a future online backend. Your feed stays safely saved on this device.',
        ),
      ) {
    _boundaryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = _ref.read(serverTimeServiceProvider).nowUtc();
      final cycle = RotationClock.cycleFor(now);
      if (cycle.cycleId != state.cycle.cycleId) {
        _pendingTransition = RotationTransitionEvent(cycleId: cycle.cycleId);
        state = state.copyWith(cycle: cycle);
      }
    });
  }

  final Ref _ref;
  Timer? _boundaryTimer;
  RotationTransitionEvent? _pendingTransition;

  RotationTransitionEvent? get pendingTransition => _pendingTransition;

  void consumeTransition() {
    _pendingTransition = null;
  }

  void refreshCycle() {
    final now = _ref.read(serverTimeServiceProvider).nowUtc();
    state = state.copyWith(cycle: RotationClock.cycleFor(now));
  }

  @override
  void dispose() {
    _boundaryTimer?.cancel();
    super.dispose();
  }
}

final exchangeControllerProvider =
    StateNotifierProvider<ExchangeController, ExchangeSnapshot>((ref) {
      return ExchangeController(ref);
    });
