import 'package:drift/drift.dart';
import 'app_database.dart';
import 'note_entity.dart';

part 'note_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  /// Watch all notes — live stream, ordered newest first
  Stream<List<Note>> watchAllNotes() => (select(notes)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  /// One-time fetch all notes
  Future<List<Note>> getAllNotes() => (select(notes)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .get();

  /// Fetch single note by ID
  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Full-text search across title, summary, original text
  Future<List<Note>> searchNotes(String query) => (select(notes)
        ..where((t) =>
            t.title.like('%$query%') |
            t.summary.like('%$query%') |
            t.originalText.like('%$query%'))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .get();

  /// Get notes by category
  Future<List<Note>> getNotesByCategory(String category) => (select(notes)
        ..where((t) => t.category.equals(category))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .get();

  /// Insert a new note — returns inserted row ID
  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  /// Update existing note
  Future<bool> updateNote(NotesCompanion note) =>
      update(notes).replace(note);

  /// Delete note by ID — returns number of rows deleted
  Future<int> deleteNote(int id) =>
      (delete(notes)..where((t) => t.id.equals(id))).go();

  /// Delete all notes
  Future<int> deleteAllNotes() => delete(notes).go();

  /// Count total notes
  Future<int> countNotes() async {
    final count = notes.id.count();
    final query = selectOnly(notes)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
