import 'dart:convert';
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
  final int? id;
  final int experimentId;
  final int patientId; // Nuova colonna per l'ID del paziente
  final String curveData; // salva i dati come stringa JSON

  OgttCurve(
      {this.id,
      required this.experimentId,
      required this.patientId,
      required this.curveData});

  // Metodo per convertire una lista di numeri a JSON
  static String encodeCurveData(List<double> curveData) {
    return jsonEncode(curveData);
  }

  // Metodo per convertire JSON a una lista di numeri
  static List<double> decodeCurveData(String curveData) {
    return (jsonDecode(curveData) as List<dynamic>)
        .map((e) => e as double)
        .toList();
  }
}
