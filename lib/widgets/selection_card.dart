import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../data/selection_store.dart';
import '../models/dataset.dart';
import '../models/event_selection.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';
import 'selection_dialog.dart';

/// Shows the current cuts and how many collisions pass them. A tap opens the
/// dialog to change them. The page that uses it listens to the store.
class SelectionCard extends StatelessWidget {
  final int passed;
  final int total;

  const SelectionCard({super.key, required this.passed, required this.total});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selection = selectionStore.selection;
    final byRegion = selectionStore.dataset == Dataset.run2012;
    final cuts = [
      if (!byRegion) 'pₜ ≥ ${selection.minPt.round()} GeV',
      if (byRegion && selection.region == DetectorRegion.all)
        'All regions'
      else
        selection.region.label,
      if (!byRegion) selection.bothGlobal ? 'Both global' : 'Any muon',
    ];
    return AppCard(
      onTap: () => showSelectionDialog(context),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selection', style: AppText.cardTitle),
                const SizedBox(height: 4),
                Text(
                  cuts.join(' · '),
                  style: AppText.smallBold.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatCount(passed)} of ${formatCount(total)} '
                  'collisions pass',
                  style: AppText.small.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
          Icon(CupertinoIcons.chevron_right, size: 15, color: colors.textMuted),
        ],
      ),
    );
  }
}
