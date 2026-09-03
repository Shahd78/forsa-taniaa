import 'package:flutter/material.dart';
import '../../../core/styles/app_colors.dart';
import '../../../core/styles/app_text_styles.dart';
import '../../home/models/product_model.dart';

class NegotiableToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const NegotiableToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Negotiable',
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

class ConditionSelector extends StatelessWidget {
  final ProductCondition value;
  final ValueChanged<ProductCondition> onChanged;

  const ConditionSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Condition',
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        Row(
          children: [
            _option(
              context,
              'New',
              ProductCondition.newItem,
            ),
            const SizedBox(width: 16),
            _option(
              context,
              'Used',
              ProductCondition.used,
            ),
          ],
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    String label,
    ProductCondition condition,
  ) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<ProductCondition>(
          value: condition,
          groupValue: value,
          activeColor: AppColors.primary,
          onChanged: (v) => onChanged(v!),
        ),
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            color: textColor,
          ),
        ),
      ],
    );
  }
}