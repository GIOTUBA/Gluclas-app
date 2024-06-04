import 'package:floor/floor.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';

@Entity(
  tableName: 'OgttCurve',
  foreignKeys: [
    ForeignKey(
      childColumns: ['experimentId'],
      parentColumns: ['ID'],
      entity: ExperimentInfo,
    )
  ],
)
class OgttCurve {
  @PrimaryKey(autoGenerate: true)
  final int id;
  final int experimentId;
  final String curveData; // salva i dati come stringa JSON

  OgttCurve(this.id, this.experimentId, this.curveData);
}
