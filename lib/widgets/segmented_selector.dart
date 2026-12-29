import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Row of options where only one can be selected. T is the type of the
/// values, for example ThemeMode.
class SegmentedSelector<T> extends StatelessWidget {
  final Map<T, String> options; // value and text of each option
  final T selected;
  final ValueChanged<T> onChanged;

  const SegmentedSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final option in options.entries)
            Expanded(child: _buildOption(colors, option.key, option.value)),
        ],
      ),
    );
  }

  Widget _buildOption(AppColors colors, T value, String text) {
    final isSelected = value == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.badge),
          onTap: () => onChanged(value),
          child: SizedBox(
            height: 36,
            child: Center(
              child: Text(
                text,
                style: isSelected
                    ? AppText.smallBold.copyWith(color: colors.text)
                    : AppText.small.copyWith(
                        color: colors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
