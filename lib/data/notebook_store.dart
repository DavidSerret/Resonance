import 'package:flutter/foundation.dart';

import '../models/collision.dart';
import '../models/notebook_entry.dart';
import 'database_helper.dart';
import 'user_store.dart';

/// Saved collisions of the current user, in the notebook table.
/// It is a ChangeNotifier so the screens update when something changes.
class NotebookStore extends ChangeNotifier {
  // Copy of the rows of the current user, so the screens can read them
  // without waiting for the database.
  List<NotebookEntry> _entries = [];

  List<NotebookEntry> get entries => List.unmodifiable(_entries);

  // The saved entry for this collision, or null if it is not saved.
  NotebookEntry? find(Collision collision) {
    for (final entry in _entries) {
      if (entry.run == collision.run && entry.event == collision.event) {
        return entry;
      }
    }
    return null;
  }

  // Read: only the rows of the current user, newest first.
  Future<void> load() async {
    final userId = userStore.currentUser?.id;
    if (userId == null) {
      _entries = [];
    } else {
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query(
        'notebook',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'id DESC',
      );
      _entries = rows.map(NotebookEntry.fromMap).toList();
    }
    notifyListeners();
  }

  // Create.
  Future<void> add(
    Collision collision, {
    required String note,
    required String tag,
  }) async {
    final userId = userStore.currentUser?.id;
    if (userId == null) return;
    final db = await DatabaseHelper.instance.database;
    await db.insert('notebook', {
      'user_id': userId,
      'run': collision.run,
      'event': collision.event,
      'mass': collision.mass,
      'note': note,
      'tag': tag,
      'created_at': DateTime.now().toIso8601String(),
    });
    await load();
  }

  // Update: only the note and the tag can change.
  Future<void> update(NotebookEntry entry) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'notebook',
      {'note': entry.note, 'tag': entry.tag},
      where: 'id = ? AND user_id = ?',
      whereArgs: [entry.id, userStore.currentUser?.id],
    );
    await load();
  }

  // Delete. Checking user_id too means nobody can touch the notes of others.
  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(
      'notebook',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userStore.currentUser?.id],
    );
    await load();
  }
}

final notebookStore = NotebookStore();
