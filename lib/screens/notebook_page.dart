import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../data/notebook_store.dart';
import '../models/notebook_entry.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_buttons.dart';
import '../widgets/common.dart';
import '../widgets/notebook_dialogs.dart';

class NotebookPage extends StatelessWidget {
  final VoidCallback onProfile;
  final VoidCallback onExplore;

  const NotebookPage({
    super.key,
    required this.onProfile,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    // Builds again every time the notebook changes.
    return ListenableBuilder(
      listenable: notebookStore,
      builder: (context, _) {
        final entries = notebookStore.entries;
        return PageBody(
          children: [
            BrandHeader(onProfile: onProfile),
            const SizedBox(height: 18),
            const PageTitle(
              eyebrow: 'Field notes',
              title: 'Notebook',
              subtitle: 'Save collisions and record what you notice.',
            ),
            const SizedBox(height: 20),
            if (entries.isEmpty)
              ..._buildEmpty(context)
            else ...[
              Eyebrow(
                '${entries.length} saved '
                '${entries.length == 1 ? 'collision' : 'collisions'}',
              ),
              const SizedBox(height: 20),
              for (final entry in entries) ...[
                _buildEntry(context, entry),
                const SizedBox(height: 10),
              ],
            ],
          ],
        );
      },
    );
  }

  List<Widget> _buildEmpty(BuildContext context) {
    final colors = AppColors.of(context);
    return [
      AppCard(
        radius: 17,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: colors.accentSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                CupertinoIcons.bookmark,
                size: 28,
                color: colors.accent,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              'No saved collisions',
              textAlign: TextAlign.center,
              style: AppText.heading,
            ),
            const SizedBox(height: 12),
            Text(
              'Save an event from its detail view to start your notebook.',
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      PrimaryButton(text: 'Explore Collisions', onPressed: onExplore),
    ];
  }

  Widget _buildEntry(BuildContext context, NotebookEntry entry) {
    final colors = AppColors.of(context);
    return AppCard(
      radius: 17,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Event #${entry.event}', style: AppText.itemTitle),
                    const SizedBox(height: 2),
                    Text(
                      formatMass(entry.mass),
                      style: AppText.bodySmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.tag.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: AppBadge(entry.tag),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: 12),
          if (entry.note.isNotEmpty) ...[
            Text(entry.note, style: AppText.body),
            const SizedBox(height: 11),
          ],
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: 'Edit',
                  small: true,
                  textColor: colors.accent,
                  onPressed: () => showEditDialog(context, entry),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  text: 'Delete',
                  small: true,
                  textColor: colors.positive,
                  onPressed: () => showDeleteDialog(context, entry),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
