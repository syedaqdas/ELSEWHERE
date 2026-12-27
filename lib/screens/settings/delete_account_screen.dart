import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/safety_provider.dart';
import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/primary_button.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _confirmed = false;

  Future<void> _erase() async {
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check the confirmation box before erasing data.'),
        ),
      );
      return;
    }

    final ok = await ref
        .read(safetyControllerProvider.notifier)
        .eraseAllLocalData();
    if (ok && mounted) {
      context.go(RouteNames.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safetyState = ref.watch(safetyControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Erase local data')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  backgroundColor: ElsewhereColors.dangerWash,
                  borderColor: ElsewhereColors.danger.withValues(alpha: 0.4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: ElsewhereColors.danger,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'This cannot be undone',
                            style: TextStyle(
                              color: ElsewhereColors.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Erasing resets ELSEWHERE on this device and permanently deletes your local alias, birth date record, interests, preferences, and all curated feed cards.',
                        style: textTheme.bodySmall?.copyWith(
                          color: ElsewhereColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                CheckboxListTile(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: ElsewhereColors.danger,
                  title: Text(
                    'I understand all locally stored ELSEWHERE data on this device will be permanently cleared.',
                    style: textTheme.bodySmall?.copyWith(
                      color: ElsewhereColors.textSecondary,
                    ),
                  ),
                ),
                if (safetyState.error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    safetyState.error!,
                    style: textTheme.bodySmall?.copyWith(
                      color: ElsewhereColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Erase all local data',
                  destructive: true,
                  isLoading: safetyState.isBusy,
                  icon: Icons.delete_forever_outlined,
                  onPressed: _erase,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
