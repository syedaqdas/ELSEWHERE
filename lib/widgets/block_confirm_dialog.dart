import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';

Future<bool> showBlockConfirmDialog(
  BuildContext context, {
  required String username,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Block @$username?'),
      content: const Text(
        'This immediately ends today’s exchange and removes access to each other’s feeds. You will never be paired together again unless you unblock them in Settings.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(foregroundColor: ElsewhereColors.danger),
          child: const Text('Block'),
        ),
      ],
    ),
  );
  return result ?? false;
}
