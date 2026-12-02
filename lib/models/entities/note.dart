import 'package:floor/floor.dart';
import 'experiment_info.dart';
import 'experiment_data.dart';

@Entity(
  tableName: 'Notes',
  foreignKeys: [
    ForeignKey(
      childColumns: ['IDExperiment'],
      parentColumns: ['ID'],
      entity: ExperimentInfo,
    ),
    ForeignKey(
      childColumns: [
        'dataId',
        'IDExperiment',
        'version'
      ], // Chiave primaria composta
      parentColumns: [
        'ID',
        'IDExperiment',
        'version'
      ], // Chiavi corrispondenti in ExperimentData
      entity: ExperimentData,
    ),
  ],
)
class Note {
  @PrimaryKey(autoGenerate: true)
  final int? noteId;

  final String noteText;
  final DateTime noteTime;

  final int?
      IDExperiment; // ID dell'esperimento, se collegato a un esperimento specifico

  final int?
      dataId; // ID del dato sperimentale, se collegato a un dato specifico
  final int? version; // Versione del dato specifico a cui la nota è collegata

  final bool
      isLinkedToData; // Indica se la nota è legata a dati specifici o meno

  Note({
    this.noteId,
    required this.noteText,
    required this.noteTime,
    this.IDExperiment,
    this.dataId,
    this.version,
    required this.isLinkedToData,
  });
}
