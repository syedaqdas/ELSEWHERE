import 'package:flutter/material.dart';

import '../services/haptics_service.dart';
import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final bg = destructive ? ElsewhereColors.danger : ElsewhereColors.lavender;
    const fg = ElsewhereColors.textInverse;
    final enabled = onPressed != null && !isLoading;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: enabled
            ? () {
                HapticsService.light();
                onPressed!();
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: ElsewhereColors.surfaceElevated,
          disabledForegroundColor: ElsewhereColors.textTertiary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19),
                    const SizedBox(width: 9),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}
