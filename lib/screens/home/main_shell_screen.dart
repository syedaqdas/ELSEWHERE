import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/exchange_provider.dart';
import '../../theme/elsewhere_colors.dart';
import '../../utilities/rotation_clock.dart';
import '../../widgets/rotation_transition_overlay.dart';
import '../exchange/exchange_screen.dart';
import '../feed/my_feed_screen.dart';
import '../settings/settings_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen>
    with WidgetsBindingObserver {
  int _tabIndex = 0;
  String? _activeTransitionCycleId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(exchangeControllerProvider.notifier).refreshCycle();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(exchangeControllerProvider);
    final controller = ref.read(exchangeControllerProvider.notifier);
    final pending = controller.pendingTransition;

    if (pending != null && _activeTransitionCycleId != pending.cycleId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _activeTransitionCycleId = pending.cycleId);
          controller.consumeTransition();
        }
      });
    }

    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: _tabIndex,
            children: [
              ExchangeScreen(
                onJumpToMyFeed: () => setState(() => _tabIndex = 1),
              ),
              const MyFeedScreen(),
              const SettingsScreen(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: ElsewhereColors.surfaceBlack,
              border: Border(top: BorderSide(color: ElsewhereColors.divider)),
            ),
            child: BottomNavigationBar(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              selectedFontSize: 11.5,
              unselectedFontSize: 11.5,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.public_outlined),
                  activeIcon: Icon(Icons.public_rounded),
                  label: 'Exchange',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.layers_outlined),
                  activeIcon: Icon(Icons.layers_rounded),
                  label: 'My Feed',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.tune_outlined),
                  activeIcon: Icon(Icons.tune_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
        if (_activeTransitionCycleId != null)
          Positioned.fill(
            child: RotationTransitionOverlay(
              cycleLabel: RotationClock.formatFriendlyCycleDate(
                _activeTransitionCycleId!,
              ),
              onComplete: () {
                if (mounted) setState(() => _activeTransitionCycleId = null);
              },
            ),
          ),
      ],
    );
  }
}
