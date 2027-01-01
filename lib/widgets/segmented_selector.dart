import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Row of options where only one can be selected. T is the type of the
/// values, for example ThemeMode.
class SegmentedSelector<T> extends StatelessWidget {
  final Map<T, String> options; // value and text of each option
  final T selected;
  final ValueChanged<T>? onChanged; // null disables it

  const SegmentedSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final row = Container(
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
    return onChanged == null ? Opacity(opacity: 0.45, child: row) : row;
  }

  Widget _buildOption(AppColors colors, T value, String text) {
    final isSelected = value == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: onChanged != null,
      child: Material(
        color: isSelected ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.badge),
          onTap: onChanged == null ? null : () => onChanged!(value),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            // Long options shrink to stay in one line.
            child: FittedBox(
              fit: BoxFit.scaleDown,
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
