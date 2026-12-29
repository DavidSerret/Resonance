import 'package:flutter/foundation.dart';

import '../models/collision.dart';
import '../models/notebook_entry.dart';
import 'user_store.dart';

/// Saved collisions. In memory for now, like the accounts.
/// It is a ChangeNotifier so the screens update when something changes.
class NotebookStore extends ChangeNotifier {
  final List<NotebookEntry> _entries = [];
  int _nextId = 1;

  String get _email => userStore.currentUser?.email ?? '';

  // Entries of the current user, newest first.
  List<NotebookEntry> get entries {
    return _entries.reversed.where((e) => e.userEmail == _email).toList();
  }

  // The saved entry for this collision, or null if it is not saved.
  NotebookEntry? find(Collision collision) {
    for (final entry in entries) {
      if (entry.run == collision.run && entry.event == collision.event) {
        return entry;
      }
    }
    return null;
  }

  Future<void> add(
    Collision collision, {
    required String note,
    required String tag,
  }) async {
    _entries.add(
      NotebookEntry(
        id: _nextId++,
        userEmail: _email,
        run: collision.run,
        event: collision.event,
        mass: collision.mass,
        note: note,
        tag: tag,
      ),
    );
    notifyListeners();
  }

  Future<void> update(NotebookEntry entry) async {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    _entries[index] = entry;
    notifyListeners();
  }

  Future<void> delete(int id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

final notebookStore = NotebookStore();
