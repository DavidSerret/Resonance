/// A collision saved by a user, with a note and a tag.
class NotebookEntry {
  final int id;
  final String userEmail;
  final int run;
  final int event;
  final double mass;
  final String note;
  final String tag;

  const NotebookEntry({
    required this.id,
    required this.userEmail,
    required this.run,
    required this.event,
    required this.mass,
    required this.note,
    required this.tag,
  });

  // Copy with a new note and tag. The collision itself never changes.
  NotebookEntry withText({required String note, required String tag}) {
    return NotebookEntry(
      id: id,
      userEmail: userEmail,
      run: run,
      event: event,
      mass: mass,
      note: note,
      tag: tag,
    );
  }
}
