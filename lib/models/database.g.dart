// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static _$AppDatabaseBuilder databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static _$AppDatabaseBuilder inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  /// Adds migrations to the builder.
  _$AppDatabaseBuilder addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  /// Adds a database [Callback] to the builder.
  _$AppDatabaseBuilder addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  /// Creates the database and initializes it.
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  ExperimentInfoDao? _experimentInfoDaoInstance;

  ExperimentDataDao? _experimentDataDaoInstance;

  OgttCurveDao? _ogttCurveDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `ExperimentInfo` (`ID` INTEGER NOT NULL, `pzId` TEXT NOT NULL, `pzgender` TEXT NOT NULL, `ticGlobal` INTEGER NOT NULL, `tStart` INTEGER NOT NULL, `stopped` INTEGER NOT NULL, `pzage` INTEGER NOT NULL, `pzweight` INTEGER NOT NULL, `pzheight` INTEGER NOT NULL, `typeofclamp` TEXT NOT NULL, `pzgroup` TEXT NOT NULL, PRIMARY KEY (`ID`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `ExperimentData` (`ID` INTEGER NOT NULL, `measurements` REAL NOT NULL, `time_measurement` INTEGER NOT NULL, `IDExperiment` INTEGER NOT NULL, `time_tic` INTEGER NOT NULL, `suggested_dose` REAL NOT NULL, `manual_dose` REAL NOT NULL, `selectedIsSuggested` INTEGER NOT NULL, `time_dose` INTEGER NOT NULL, `sum_error` REAL NOT NULL, `isDoseAlreadyInserted` INTEGER NOT NULL, FOREIGN KEY (`IDExperiment`) REFERENCES `ExperimentInfo` (`ID`) ON UPDATE NO ACTION ON DELETE NO ACTION, PRIMARY KEY (`ID`, `IDExperiment`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `OgttCurve` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `experimentId` INTEGER NOT NULL, `patientId` INTEGER NOT NULL, `curveData` TEXT NOT NULL, FOREIGN KEY (`experimentId`) REFERENCES `ExperimentInfo` (`ID`) ON UPDATE NO ACTION ON DELETE NO ACTION)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  ExperimentInfoDao get experimentInfoDao {
    return _experimentInfoDaoInstance ??=
        _$ExperimentInfoDao(database, changeListener);
  }

  @override
  ExperimentDataDao get experimentDataDao {
    return _experimentDataDaoInstance ??=
        _$ExperimentDataDao(database, changeListener);
  }

  @override
  OgttCurveDao get ogttCurveDao {
    return _ogttCurveDaoInstance ??= _$OgttCurveDao(database, changeListener);
  }
}

class _$ExperimentInfoDao extends ExperimentInfoDao {
  _$ExperimentInfoDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _experimentInfoInsertionAdapter = InsertionAdapter(
            database,
            'ExperimentInfo',
            (ExperimentInfo item) => <String, Object?>{
                  'ID': item.ID,
                  'pzId': item.pzId,
                  'pzgender': item.pzgender,
                  'ticGlobal': item.ticGlobal,
                  'tStart': _dateTimeConverter.encode(item.tStart),
                  'stopped': item.stopped ? 1 : 0,
                  'pzage': item.pzage,
                  'pzweight': item.pzweight,
                  'pzheight': item.pzheight,
                  'typeofclamp': item.typeofclamp,
                  'pzgroup': item.pzgroup
                }),
        _experimentInfoUpdateAdapter = UpdateAdapter(
            database,
            'ExperimentInfo',
            ['ID'],
            (ExperimentInfo item) => <String, Object?>{
                  'ID': item.ID,
                  'pzId': item.pzId,
                  'pzgender': item.pzgender,
                  'ticGlobal': item.ticGlobal,
                  'tStart': _dateTimeConverter.encode(item.tStart),
                  'stopped': item.stopped ? 1 : 0,
                  'pzage': item.pzage,
                  'pzweight': item.pzweight,
                  'pzheight': item.pzheight,
                  'typeofclamp': item.typeofclamp,
                  'pzgroup': item.pzgroup
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ExperimentInfo> _experimentInfoInsertionAdapter;

  final UpdateAdapter<ExperimentInfo> _experimentInfoUpdateAdapter;

  @override
  Future<void> deleteAllExperiment() async {
    await _queryAdapter.queryNoReturn('DELETE FROM ExperimentInfo');
  }

  @override
  Future<int?> findLastExperimentId() async {
    return _queryAdapter.query(
        'SELECT ID FROM ExperimentInfo ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<ExperimentInfo?> findOneExperiment(int id) async {
    return _queryAdapter.query('SELECT * FROM ExperimentInfo WHERE ID =?1',
        mapper: (Map<String, Object?> row) => ExperimentInfo(
            row['ID'] as int,
            row['pzId'] as String,
            row['pzgender'] as String,
            row['ticGlobal'] as int,
            _dateTimeConverter.decode(row['tStart'] as int),
            (row['stopped'] as int) != 0,
            row['pzage'] as int,
            row['pzweight'] as int,
            row['pzheight'] as int,
            row['typeofclamp'] as String,
            row['pzgroup'] as String),
        arguments: [id]);
  }

  @override
  Future<int?> findOneExperimentInfoTIC(int id) async {
    return _queryAdapter.query(
        'SELECT ticGlobal FROM ExperimentInfo WHERE ID = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [id]);
  }

  @override
  Future<List<ExperimentInfo>> findAllExperiment() async {
    return _queryAdapter.queryList('SELECT * FROM ExperimentInfo',
        mapper: (Map<String, Object?> row) => ExperimentInfo(
            row['ID'] as int,
            row['pzId'] as String,
            row['pzgender'] as String,
            row['ticGlobal'] as int,
            _dateTimeConverter.decode(row['tStart'] as int),
            (row['stopped'] as int) != 0,
            row['pzage'] as int,
            row['pzweight'] as int,
            row['pzheight'] as int,
            row['typeofclamp'] as String,
            row['pzgroup'] as String));
  }

  @override
  Future<List<int>> findAllExperimentID() async {
    return _queryAdapter.queryList('SELECT ID FROM ExperimentInfo',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<List<int>> findStoppedExperimentIDs() async {
    return _queryAdapter.queryList(
        'SELECT ID FROM ExperimentInfo WHERE stopped = 1',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<List<int>> findActiveExperimentIDs() async {
    return _queryAdapter.queryList(
        'SELECT ID FROM ExperimentInfo WHERE stopped = 0',
        mapper: (Map<String, Object?> row) => row.values.first as int);
  }

  @override
  Future<void> deleteStoppedExperiment(int id) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM ExperimentInfo WHERE ID = ?1 AND stopped = 1',
        arguments: [id]);
  }

  @override
  Future<void> addExperiment(ExperimentInfo experimentInfo) async {
    await _experimentInfoInsertionAdapter.insert(
        experimentInfo, OnConflictStrategy.ignore);
  }

  @override
  Future<void> insertName(ExperimentInfo pzname) async {
    await _experimentInfoInsertionAdapter.insert(
        pzname, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertSurname(ExperimentInfo pzsurname) async {
    await _experimentInfoInsertionAdapter.insert(
        pzsurname, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertExperimentInfo(ExperimentInfo experimentInfo) async {
    await _experimentInfoInsertionAdapter.insert(
        experimentInfo, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateOneExperiment(ExperimentInfo experimentInfo) async {
    await _experimentInfoUpdateAdapter.update(
        experimentInfo, OnConflictStrategy.replace);
  }
}

class _$ExperimentDataDao extends ExperimentDataDao {
  _$ExperimentDataDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _experimentDataInsertionAdapter = InsertionAdapter(
            database,
            'ExperimentData',
            (ExperimentData item) => <String, Object?>{
                  'ID': item.ID,
                  'measurements': item.measurements,
                  'time_measurement':
                      _dateTimeConverter.encode(item.time_measurement),
                  'IDExperiment': item.IDExperiment,
                  'time_tic': item.time_tic,
                  'suggested_dose': item.suggested_dose,
                  'manual_dose': item.manual_dose,
                  'selectedIsSuggested': item.selectedIsSuggested ? 1 : 0,
                  'time_dose': _dateTimeConverter.encode(item.time_dose),
                  'sum_error': item.sum_error,
                  'isDoseAlreadyInserted': item.isDoseAlreadyInserted ? 1 : 0
                }),
        _experimentDataUpdateAdapter = UpdateAdapter(
            database,
            'ExperimentData',
            ['ID', 'IDExperiment'],
            (ExperimentData item) => <String, Object?>{
                  'ID': item.ID,
                  'measurements': item.measurements,
                  'time_measurement':
                      _dateTimeConverter.encode(item.time_measurement),
                  'IDExperiment': item.IDExperiment,
                  'time_tic': item.time_tic,
                  'suggested_dose': item.suggested_dose,
                  'manual_dose': item.manual_dose,
                  'selectedIsSuggested': item.selectedIsSuggested ? 1 : 0,
                  'time_dose': _dateTimeConverter.encode(item.time_dose),
                  'sum_error': item.sum_error,
                  'isDoseAlreadyInserted': item.isDoseAlreadyInserted ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ExperimentData> _experimentDataInsertionAdapter;

  final UpdateAdapter<ExperimentData> _experimentDataUpdateAdapter;

  @override
  Future<List<ExperimentData>> findExperimentData(int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1',
        mapper: (Map<String, Object?> row) => ExperimentData(
            row['ID'] as int,
            row['measurements'] as double,
            _dateTimeConverter.decode(row['time_measurement'] as int),
            row['IDExperiment'] as int,
            row['time_tic'] as int,
            row['suggested_dose'] as double,
            row['manual_dose'] as double,
            (row['selectedIsSuggested'] as int) != 0,
            _dateTimeConverter.decode(row['time_dose'] as int),
            row['sum_error'] as double,
            (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<int?> findLastExperimentDataId(int idExperiment) async {
    return _queryAdapter.query(
        'SELECT ID FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findLastDataOfOneExperiment(int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findAllDataOfOneExperiment(int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findLastExperimentDataById(
    int idExperiment,
    int id,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND ID = ?2 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment, id]);
  }

  @override
  Future<void> updateExperimentDataTIC(
    int idExperiment,
    int id,
  ) async {
    await _queryAdapter.queryNoReturn(
        'UPDATE ExperimentData SET time_tic = time_tic + 24 WHERE IDExperiment = ?1 AND ID = ?2',
        arguments: [idExperiment, id]);
  }

  @override
  Future<List<double?>> getLastTwoMeasurementValues(int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT measurements FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 2',
        mapper: (Map<String, Object?> row) => row.values.first as double,
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData?>> findMeasurementByTic(
    int idExperiment,
    int time_tic,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND time_tic = ?2',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment, time_tic]);
  }

  @override
  Future<ExperimentData?> findLastExperimentDataByIdExp(
      int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 2',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<void> deleteExperimentData(int idExperiment) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM ExperimentData WHERE IDExperiment = ?1',
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData>> findExperimentDataWithoutWrongDose(
      int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND isDoseAlreadyInserted = true',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<void> insertExperimentData(ExperimentData experimentData) async {
    await _experimentDataInsertionAdapter.insert(
        experimentData, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateExperimentData(ExperimentData experimentData) async {
    await _experimentDataUpdateAdapter.update(
        experimentData, OnConflictStrategy.replace);
  }
}

class _$OgttCurveDao extends OgttCurveDao {
  _$OgttCurveDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _ogttCurveInsertionAdapter = InsertionAdapter(
            database,
            'OgttCurve',
            (OgttCurve item) => <String, Object?>{
                  'id': item.id,
                  'experimentId': item.experimentId,
                  'patientId': item.patientId,
                  'curveData': item.curveData
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<OgttCurve> _ogttCurveInsertionAdapter;

  @override
  Future<OgttCurve?> findCurveByExperimentAndPazientId(
    int idExperiment,
    int patientId,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM OgttCurve WHERE IDExperiment = ?1 AND pzID = ?2',
        mapper: (Map<String, Object?> row) => OgttCurve(
            id: row['id'] as int?,
            experimentId: row['experimentId'] as int,
            patientId: row['patientId'] as int,
            curveData: row['curveData'] as String),
        arguments: [idExperiment, patientId]);
  }

  @override
  Future<void> insertOgttCurve(OgttCurve curve) async {
    await _ogttCurveInsertionAdapter.insert(curve, OnConflictStrategy.replace);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
