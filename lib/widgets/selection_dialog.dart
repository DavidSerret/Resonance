import 'package:flutter/material.dart';

import '../data/selection_store.dart';
import '../models/dataset.dart';
import '../models/event_selection.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';
import 'app_dialog.dart';
import 'segmented_selector.dart';

Future<void> showSelectionDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (_) => const _SelectionDialog(),
  );
}

class _SelectionDialog extends StatefulWidget {
  const _SelectionDialog();

  @override
  State<_SelectionDialog> createState() => _SelectionDialogState();
}

class _SelectionDialogState extends State<_SelectionDialog> {
  // Copy to edit. It is shared only with Apply, so the fits are not repeated
  // while the slider moves.
  EventSelection _selection = selectionStore.selection;

  // The histograms of 2012 only know the region of each collision.
  final bool _onlyRegion = selectionStore.dataset == Dataset.run2012;

  void _change(EventSelection selection) {
    setState(() => _selection = selection);
  }

  void _apply() {
    selectionStore.select(_selection);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    // Without these cuts, the dialog shows them as if they were not used.
    final minPt = _onlyRegion ? 0.0 : _selection.minPt;
    final bothGlobal = !_onlyRegion && _selection.bothGlobal;
    return AppDialog(
      title: 'Selection',
      children: [
        if (_onlyRegion) ...[
          Text(
            'Only the region works with 2012: the app has its histograms, not '
            'every collision.',
            style: AppText.small.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: Text('Minimum pₜ of each muon', style: AppText.label),
            ),
            Text(
              _onlyRegion ? 'Not available' : '${minPt.round()} GeV',
              style: AppText.smallBold.copyWith(color: colors.accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: colors.accent,
            inactiveTrackColor: colors.accentSoft,
            thumbColor: colors.accent,
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            disabledActiveTickMarkColor: Colors.transparent,
            disabledInactiveTickMarkColor: Colors.transparent,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
          ),
          child: Slider(
            value: minPt,
            max: 20,
            divisions: 20, // steps of 1 GeV
            semanticFormatterCallback: (value) => '${value.round()} GeV',
            onChanged: _onlyRegion
                ? null
                : (value) => _change(_selection.copyWith(minPt: value)),
          ),
        ),
        const SizedBox(height: 10),
        Text('Detector region', style: AppText.label),
        const SizedBox(height: 6),
        SegmentedSelector<DetectorRegion>(
          options: {
            for (final region in DetectorRegion.values) region: region.label,
          },
          selected: _selection.region,
          onChanged: (region) => _change(_selection.copyWith(region: region)),
        ),
        const SizedBox(height: 14),
        Text('Muon type', style: AppText.label),
        const SizedBox(height: 6),
        SegmentedSelector<bool>(
          options: const {false: 'Any', true: 'Both global'},
          selected: bothGlobal,
          onChanged: _onlyRegion
              ? null
              : (value) => _change(_selection.copyWith(bothGlobal: value)),
        ),
        const SizedBox(height: 18),
        PrimaryButton(text: 'Apply', onPressed: _apply),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                text: 'Reset',
                small: true,
                onPressed: () => _change(const EventSelection()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SecondaryButton(
                text: 'Cancel',
                small: true,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
