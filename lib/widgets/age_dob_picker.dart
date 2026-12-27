import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/elsewhere_colors.dart';
import '../theme/elsewhere_spacing.dart';
import '../utilities/age_calculator.dart';

class AgeDobPicker extends StatelessWidget {
  const AgeDobPicker({
    super.key,
    required this.selectedDate,
    required this.referenceUtc,
    required this.onChanged,
    this.errorText,
  });

  final DateTime? selectedDate;
  final DateTime referenceUtc;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  Future<void> _pickDate(BuildContext context) async {
    final now = referenceUtc;
    final initial = selectedDate ?? DateTime.utc(now.year - 22, 6, 15);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 100, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Select your date of birth (private)',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: ElsewhereColors.lavender,
              onPrimary: ElsewhereColors.textInverse,
              surface: ElsewhereColors.surface,
              onSurface: ElsewhereColors.textPrimary,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: ElsewhereColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final age = selectedDate == null
        ? null
        : AgeCalculator.calculateAge(
            dateOfBirth: selectedDate!,
            referenceUtc: referenceUtc,
          );
    final isUnderage = age != null && age < AgeCalculator.minAdultAge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _pickDate(context),
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: ElsewhereColors.surfaceBlack,
              borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
              border: Border.all(
                color: (errorText != null || isUnderage)
                    ? ElsewhereColors.danger
                    : ElsewhereColors.border,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cake_outlined,
                  size: 20,
                  color: ElsewhereColors.textTertiary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedDate == null
                        ? 'Date of birth (private)'
                        : DateFormat('d MMMM yyyy').format(selectedDate!),
                    style: textTheme.bodyLarge?.copyWith(
                      color: selectedDate == null
                          ? ElsewhereColors.textTertiary
                          : ElsewhereColors.textPrimary,
                    ),
                  ),
                ),
                if (age != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isUnderage
                          ? ElsewhereColors.dangerWash
                          : ElsewhereColors.violetWash,
                      borderRadius: BorderRadius.circular(
                        ElsewhereSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      '$age yrs',
                      style: textTheme.labelSmall?.copyWith(
                        color: isUnderage
                            ? ElsewhereColors.danger
                            : ElsewhereColors.lavender,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: ElsewhereColors.textTertiary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  errorText ?? 'Stored privately on this device. Never shared.',
                  style: textTheme.bodySmall?.copyWith(
                    color: errorText != null
                        ? ElsewhereColors.danger
                        : ElsewhereColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
