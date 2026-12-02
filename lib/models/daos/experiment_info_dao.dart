import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:floor/floor.dart';

@dao
abstract class ExperimentInfoDao {
  @Insert(onConflict: OnConflictStrategy.ignore)
  Future<void> addExperiment(ExperimentInfo experimentInfo);

  @Query('DELETE FROM ExperimentInfo')
  Future<void> deleteAllExperiment();

  //insert
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateOneExperiment(ExperimentInfo experimentInfo);

  @insert
  Future<void> insertName(ExperimentInfo pzname);
// USATA INSERT
  @insert
  Future<void> insertSurname(ExperimentInfo pzsurname);

  @Query('SELECT ID FROM ExperimentInfo ORDER BY ID DESC LIMIT 1')
  Future<int?> findLastExperimentId();

  @Query('SELECT * FROM ExperimentInfo WHERE ID =:id')
  Future<ExperimentInfo?> findOneExperiment(int id);

  @Query('SELECT ticGlobal FROM ExperimentInfo WHERE ID = :id')
  Future<int?> findOneExperimentInfoTIC(int id);

  @insert
  Future<void> insertExperimentInfo(ExperimentInfo experimentInfo);

  @Query('SELECT * FROM ExperimentInfo')
  Future<List<ExperimentInfo>> findAllExperiment();

  @Query('SELECT ID FROM ExperimentInfo')
  Future<List<int>> findAllExperimentID();

  /*@Query('UPDATE ExperimentInfo SET ticGlobal = ticGlobal + 24 WHERE ID = :id')
  Future<void> updateExperiment(ExperimentInfo experimentInfo);*/

  @Query('SELECT ID FROM ExperimentInfo WHERE stopped = 1')
  Future<List<int>> findStoppedExperimentIDs();

  @Query('SELECT ID FROM ExperimentInfo WHERE stopped = 0')
  Future<List<int>> findActiveExperimentIDs();

  @Query('DELETE FROM ExperimentInfo WHERE ID = :id AND stopped = 1')
  Future<void> deleteStoppedExperiment(int id);
}
