import 'package:flutter/material.dart';

import '../data/notebook_store.dart';
import '../models/collision.dart';
import '../models/notebook_entry.dart';
import '../models/resonance.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_buttons.dart';
import 'app_dialog.dart';
import 'common.dart';

// Opens the form for a new entry. Returns true if it was saved.
Future<bool> showSaveDialog(BuildContext context, Collision collision) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (_) => _EntryDialog(
      title: 'Save collision',
      buttonText: 'Save to Notebook',
      event: collision.event,
      mass: collision.mass,
      initialNote: '',
      initialTag: suggestTag(collision),
      onSave: (note, tag) => notebookStore.add(collision, note: note, tag: tag),
    ),
  );
  return saved ?? false;
}

// Opens the same form to change an entry. Returns true if it was saved.
Future<bool> showEditDialog(BuildContext context, NotebookEntry entry) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (_) => _EntryDialog(
      title: 'Edit saved collision',
      buttonText: 'Save changes',
      event: entry.event,
      mass: entry.mass,
      initialNote: entry.note,
      initialTag: entry.tag,
      onSave: (note, tag) {
        return notebookStore.update(entry.withText(note: note, tag: tag));
      },
    ),
  );
  return saved ?? false;
}

// Asks before deleting an entry.
Future<void> showDeleteDialog(BuildContext context, NotebookEntry entry) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (context) {
      final colors = AppColors.of(context);
      return AppDialog(
        title: 'Delete saved collision?',
        children: [
          Text(
            'Your note and tag will be removed. The original collision is '
            'unaffected.',
            style: AppText.body.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 14),
          SecondaryButton(
            text: 'Delete collision',
            textColor: colors.positive,
            color: colors.positiveSoft,
            onPressed: () => Navigator.pop(context, true),
          ),
          const SizedBox(height: 14),
          SecondaryButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      );
    },
  );
  // null means that the dialog was closed by tapping outside.
  if (confirmed ?? false) await notebookStore.delete(entry.id);
}

class _EntryDialog extends StatefulWidget {
  final String title;
  final String buttonText;
  final int event;
  final double mass;
  final String initialNote;
  final String initialTag;
  final Future<void> Function(String note, String tag) onSave;

  const _EntryDialog({
    required this.title,
    required this.buttonText,
    required this.event,
    required this.mass,
    required this.initialNote,
    required this.initialTag,
    required this.onSave,
  });

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  bool _busy = false; // a second tap would save the collision twice
  late final _noteController = TextEditingController(text: widget.initialNote);
  late final _tagController = TextEditingController(text: widget.initialTag);

  @override
  void dispose() {
    _noteController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    _busy = true;
    await widget
        .onSave(_noteController.text.trim(), _tagController.text.trim())
        .whenComplete(() => _busy = false);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: widget.title,
      children: [
        Text(
          'Event #${widget.event} · ${formatMass(widget.mass)}',
          style: AppText.body.copyWith(color: AppColors.of(context).textMuted),
        ),
        const SizedBox(height: 14),
        LabeledField(
          label: 'Note',
          controller: _noteController,
          hint: 'What did you notice?',
          maxLines: 3,
          tinted: true,
        ),
        const SizedBox(height: 14),
        LabeledField(
          label: 'Tag',
          controller: _tagController,
          hint: 'Z candidate',
          tinted: true,
        ),
        const SizedBox(height: 14),
        PrimaryButton(text: widget.buttonText, onPressed: _save),
        const SizedBox(height: 10),
        SecondaryButton(
          text: 'Cancel',
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
