/// A collision saved by a user, with a note and a tag.
class NotebookEntry {
  final int id;
  final int userId;
  final int run;
  final int event;
  final double mass;
  final String note;
  final String tag;
  final DateTime createdAt;

  const NotebookEntry({
    required this.id,
    required this.userId,
    required this.run,
    required this.event,
    required this.mass,
    required this.note,
    required this.tag,
    required this.createdAt,
  });

  // Builds an entry from a row of the notebook table.
  factory NotebookEntry.fromMap(Map<String, Object?> row) {
    return NotebookEntry(
      id: row['id'] as int,
      userId: row['user_id'] as int,
      run: row['run'] as int,
      event: row['event'] as int,
      mass: row['mass'] as double,
      note: row['note'] as String,
      tag: row['tag'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  // Copy with a new note and tag. The collision itself never changes.
  NotebookEntry withText({required String note, required String tag}) {
    return NotebookEntry(
      id: id,
      userId: userId,
      run: run,
      event: event,
      mass: mass,
      note: note,
      tag: tag,
      createdAt: createdAt,
    );
  }
}
