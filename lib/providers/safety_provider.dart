import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utilities/error_mapper.dart';
import 'auth_provider.dart';

class SafetyActionState {
  const SafetyActionState({this.isBusy = false, this.error});
  final bool isBusy;
  final String? error;
}

class SafetyController extends StateNotifier<SafetyActionState> {
  SafetyController(this._ref) : super(const SafetyActionState());

  final Ref _ref;

  Future<bool> eraseAllLocalData() async {
    state = const SafetyActionState(isBusy: true);
    try {
      await _ref
          .read(localProfileControllerProvider.notifier)
          .eraseAllLocalData();
      state = const SafetyActionState();
      return true;
    } catch (e) {
      state = SafetyActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }
}

final safetyControllerProvider =
    StateNotifierProvider<SafetyController, SafetyActionState>((ref) {
      return SafetyController(ref);
    });
