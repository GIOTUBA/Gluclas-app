import 'package:floor/floor.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';

@Entity(
  tableName: 'ExperimentData',
  primaryKeys: ['ID', 'IDExperiment'],
  foreignKeys: [
    ForeignKey(
      childColumns: ['IDExperiment'], //la IDExperiment
      parentColumns: ['ID'], //corrisponde alla ID di experimentinfo
      entity: ExperimentInfo,
    )
  ],
)
class ExperimentData {
  @PrimaryKey(autoGenerate: false)
  final int ID; //ID del dato
  final double measurements; //valore INR
  final DateTime time_measurement; //Tempo inserimento
  final int IDExperiment;
  int time_tic = 0;
  double suggested_dose = -0.1;
  double manual_dose = -0.1;
  bool selectedIsSuggested = true; //la selezionata è la suggerita
  DateTime time_dose = DateTime(2023, 12, 2, 15, 30, 0);
  double sum_error = 0;
  bool isDoseAlreadyInserted = false;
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
      this.isDoseAlreadyInserted);
  // Named constructor for creating an instance without specifying the ID
}
