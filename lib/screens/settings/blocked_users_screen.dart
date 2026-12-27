import 'package:flutter/material.dart';

import '../../widgets/ambient_backdrop.dart';
import '../../widgets/empty_state_view.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked users')),
      body: const AmbientBackdrop(
        child: SafeArea(
          child: EmptyStateView(
            icon: Icons.shield_outlined,
            title: 'No remote users connected',
            subtitle:
                'This standalone release does not connect to other users or store remote block lists. Blocking controls activate automatically with a future online backend.',
          ),
        ),
      ),
    );
  }
}
