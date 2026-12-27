import 'package:flutter/material.dart';

import '../theme/elsewhere_colors.dart';
import 'empty_state_view.dart';

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Could not load right now',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.error_outline_rounded,
      title: title,
      subtitle: message,
      ctaLabel: 'Try again',
      onCta: onRetry,
      secondaryWidget: const Text(
        'Check your connection and retry.',
        style: TextStyle(fontSize: 12, color: ElsewhereColors.textTertiary),
      ),
    );
  }
}
