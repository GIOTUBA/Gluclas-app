import 'package:gluclas_app/models/entities/ogtt_curve.dart';
import 'package:floor/floor.dart';

@dao
abstract class OgttCurveDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertOgttCurve(OgttCurve curve);

  @Query(
      'SELECT * FROM OgttCurve WHERE IDExperiment = :idExperiment AND pzID = :patientId')
  Future<OgttCurve?> findCurveByExperimentAndPazientId(
      int idExperiment, int patientId);
}
