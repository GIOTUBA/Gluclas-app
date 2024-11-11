import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:floor/floor.dart';

@dao
abstract class ExperimentDataDao {
  @insert
  Future<void> insertExperimentData(ExperimentData experimentData);

  @Query('SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment')
  Future<List<ExperimentData>> findExperimentData(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND isDeleted = 0')
  Future<List<ExperimentData>> findExperimentDataNotDeleted(int idExperiment);

  @Query(
      'SELECT ID FROM ExperimentData WHERE IDExperiment = :idExperiment ORDER BY ID DESC LIMIT 1')
  Future<int?> findLastExperimentDataId(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment ORDER BY ID DESC LIMIT 1')
  Future<ExperimentData?> findLastDataOfOneExperiment(int idExperiment);

  @Query('SELECT * FROM ExperimentData '
      'WHERE IDExperiment = :idExperiment '
      'ORDER BY ID DESC LIMIT 1')
  Future<ExperimentData?> findAllDataOfOneExperiment(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND ID = :id ORDER BY ID DESC LIMIT 1')
  Future<ExperimentData?> findLastExperimentDataById(int idExperiment, int id);

  @Query(
      'UPDATE ExperimentData SET time_tic = time_tic + 24 WHERE IDExperiment = :idExperiment AND ID = :id')
  Future<void> updateExperimentDataTIC(int idExperiment, int id);

  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateExperimentData(ExperimentData experimentData);

  @Query(
      'SELECT measurements FROM ExperimentData WHERE IDExperiment = :idExperiment ORDER BY ID DESC LIMIT 2')
  Future<List<double?>> getLastTwoMeasurementValues(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND time_tic = :time_tic')
  Future<List<ExperimentData?>> findMeasurementByTic(
      int idExperiment, int time_tic);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND time_tic = :time_tic AND isDeleted=0')
  Future<List<ExperimentData?>> findMeasurementByTicNotDeleted(
      int idExperiment, int time_tic);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment ORDER BY ID DESC LIMIT 1')
  Future<ExperimentData?> findLastExperimentDataByIdExp(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND isDeleted = 0 AND isBGold = 0 AND isGIRold = 0 ORDER BY ID DESC LIMIT 1')
  Future<ExperimentData?> findLastExperimentDataByIdExpNotDeletedNotOld(
      int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment ORDER BY ID DESC LIMIT 2')
  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND isDeleted = 0 AND isBGold = 0 AND isGIRold = 0 ORDER BY ID DESC LIMIT 2')
  Future<List<ExperimentData?>> getLastTwoLinesNotDeletedNotOld(
      int idExperiment);

  @Query('DELETE FROM ExperimentData WHERE IDExperiment = :idExperiment')
  Future<void> deleteExperimentData(int idExperiment);

  @Query(
      'SELECT * FROM ExperimentData WHERE IDExperiment = :idExperiment AND isDoseAlreadyInserted = true')
  Future<List<ExperimentData>> findExperimentDataWithoutWrongDose(
      int idExperiment);

  @Query(
      'DELETE FROM ExperimentData WHERE IDExperiment = :idExperiment AND ID = :id')
  Future<void> deleteExperimentDataById(int idExperiment, int id);
}
