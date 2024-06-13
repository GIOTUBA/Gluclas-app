import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:gluclas_app/models/daos/experiment_info_dao.dart';
import 'package:gluclas_app/models/daos/experiment_data_dao.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/dateTime_converter.dart';

part 'database.g.dart';

@TypeConverters([DateTimeConverter])
@Database(version: 1, entities: [ExperimentInfo, ExperimentData])
abstract class AppDatabase extends FloorDatabase {
  ExperimentInfoDao get experimentInfoDao;
  ExperimentDataDao get experimentDataDao;
}
