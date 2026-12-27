import 'package:flutter/material.dart';

import '../services/haptics_service.dart';
import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';

class InterestChip extends StatelessWidget {
  const InterestChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticsService.selection();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? ElsewhereColors.violetWash
              : ElsewhereColors.surface,
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusPill),
          border: Border.all(
            color: selected ? ElsewhereColors.lavender : ElsewhereColors.border,
            width: selected ? 1.2 : 1,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected
                ? ElsewhereColors.lavenderSoft
                : ElsewhereColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
