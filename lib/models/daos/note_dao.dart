import 'package:floor/floor.dart';
import 'package:gluclas_app/models/entities/note.dart';

@dao
abstract class NoteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertNote(Note note);

  @Query('SELECT * FROM Notes WHERE IDExperiment = :experimentId')
  Future<List<Note>> findNotesByExperiment(int experimentId);

  @Query(
      'SELECT * FROM Notes WHERE IDExperiment = :experimentId AND isLinkedToData = 0')
  Future<List<Note>> findNonLinkedNotesByExperiment(int experimentId);

  @Query(
      'SELECT * FROM Notes WHERE dataId = :dataId AND isLinkedToData = 1 AND IDExperiment = :experimentId')
  Future<List<Note>> findNotesByData(int dataId, int experimentId);

  @Query('DELETE FROM Notes WHERE noteId = :noteId')
  Future<void> deleteNoteById(int noteId);

  @Query('SELECT * FROM Notes WHERE isLinkedToData = 0')
  Future<List<Note>> findAllGeneralNotes();

  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateNote(Note note);
}
