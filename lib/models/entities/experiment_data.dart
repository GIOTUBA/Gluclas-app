import 'package:floor/floor.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';

@Entity(
  tableName: 'ExperimentData',
  primaryKeys: ['ID', 'IDExperiment', 'version'],
  foreignKeys: [
    ForeignKey(
      childColumns: ['IDExperiment'],
      parentColumns: ['ID'],
      entity: ExperimentInfo,
    )
  ],
)
class ExperimentData {
  @PrimaryKey(autoGenerate: false)
  final int ID;
  double measurements;
  DateTime time_measurement;
  final int IDExperiment;
  int time_tic = 0;
  double suggested_dose = -77;
  double manual_dose = -77;
  bool selectedIsSuggested = true;
  DateTime time_dose = DateTime(2023, 12, 2, 15, 30, 0);
  double sum_error = 0;
  bool isDoseAlreadyInserted = false;
  bool isModifiedBG;
  bool isModifiedGIR;
  DateTime modificationTime;
  DateTime deletionTime;
  int version;
  bool isBGinserted;
  bool isDeleted;
  bool isBGold;
  bool isGIRold;

  ExperimentData(
    this.ID,
    this.measurements,
    this.time_measurement,
    this.IDExperiment,
    this.time_tic,
    this.suggested_dose,
    this.manual_dose,
    this.selectedIsSuggested,
    this.time_dose,
    this.sum_error,
    this.isDoseAlreadyInserted,
    this.isModifiedBG,
    this.isModifiedGIR,
    this.modificationTime,
    this.deletionTime,
    this.version,
    this.isBGinserted,
    this.isDeleted,
    this.isBGold,
    this.isGIRold,
  );
}
