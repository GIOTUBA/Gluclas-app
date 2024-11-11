// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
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

  NoteDao? _noteDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 2,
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
            'CREATE TABLE IF NOT EXISTS `ExperimentInfo` (`ID` INTEGER NOT NULL, `pzId` TEXT NOT NULL, `pzgender` TEXT NOT NULL, `ticGlobal` INTEGER NOT NULL, `tStart` INTEGER NOT NULL, `stopped` INTEGER NOT NULL, `pzage` INTEGER NOT NULL, `pzweight` REAL NOT NULL, `pzheight` REAL NOT NULL, `typeofclamp` TEXT NOT NULL, `pzgroup` TEXT NOT NULL, `ogtt_curve` TEXT NOT NULL, `time_curve` TEXT NOT NULL, `glucose_concentration` REAL NOT NULL, PRIMARY KEY (`ID`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `ExperimentData` (`ID` INTEGER NOT NULL, `measurements` REAL NOT NULL, `time_measurement` INTEGER NOT NULL, `IDExperiment` INTEGER NOT NULL, `time_tic` INTEGER NOT NULL, `suggested_dose` REAL NOT NULL, `manual_dose` REAL NOT NULL, `selectedIsSuggested` INTEGER NOT NULL, `time_dose` INTEGER NOT NULL, `sum_error` REAL NOT NULL, `isDoseAlreadyInserted` INTEGER NOT NULL, `isModifiedBG` INTEGER NOT NULL, `isModifiedGIR` INTEGER NOT NULL, `modificationTime` INTEGER NOT NULL, `deletionTime` INTEGER NOT NULL, `version` INTEGER NOT NULL, `isBGinserted` INTEGER NOT NULL, `isDeleted` INTEGER NOT NULL, `isBGold` INTEGER NOT NULL, `isGIRold` INTEGER NOT NULL, FOREIGN KEY (`IDExperiment`) REFERENCES `ExperimentInfo` (`ID`) ON UPDATE NO ACTION ON DELETE NO ACTION, PRIMARY KEY (`ID`, `IDExperiment`, `version`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Notes` (`noteId` INTEGER PRIMARY KEY AUTOINCREMENT, `noteText` TEXT NOT NULL, `noteTime` INTEGER NOT NULL, `IDExperiment` INTEGER, `dataId` INTEGER, `version` INTEGER, `isLinkedToData` INTEGER NOT NULL, FOREIGN KEY (`IDExperiment`) REFERENCES `ExperimentInfo` (`ID`) ON UPDATE NO ACTION ON DELETE NO ACTION, FOREIGN KEY (`dataId`, `IDExperiment`, `version`) REFERENCES `ExperimentData` (`ID`, `IDExperiment`, `version`) ON UPDATE NO ACTION ON DELETE NO ACTION)');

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
  NoteDao get noteDao {
    return _noteDaoInstance ??= _$NoteDao(database, changeListener);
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
                  'pzgroup': item.pzgroup,
                  'ogtt_curve': item.ogtt_curve,
                  'time_curve': item.time_curve,
                  'glucose_concentration': item.glucose_concentration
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
                  'pzgroup': item.pzgroup,
                  'ogtt_curve': item.ogtt_curve,
                  'time_curve': item.time_curve,
                  'glucose_concentration': item.glucose_concentration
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
            row['pzweight'] as double,
            row['pzheight'] as double,
            row['typeofclamp'] as String,
            row['pzgroup'] as String,
            row['ogtt_curve'] as String,
            row['time_curve'] as String,
            row['glucose_concentration'] as double),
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
            row['pzweight'] as double,
            row['pzheight'] as double,
            row['typeofclamp'] as String,
            row['pzgroup'] as String,
            row['ogtt_curve'] as String,
            row['time_curve'] as String,
            row['glucose_concentration'] as double));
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
                  'isDoseAlreadyInserted': item.isDoseAlreadyInserted ? 1 : 0,
                  'isModifiedBG': item.isModifiedBG ? 1 : 0,
                  'isModifiedGIR': item.isModifiedGIR ? 1 : 0,
                  'modificationTime':
                      _dateTimeConverter.encode(item.modificationTime),
                  'deletionTime': _dateTimeConverter.encode(item.deletionTime),
                  'version': item.version,
                  'isBGinserted': item.isBGinserted ? 1 : 0,
                  'isDeleted': item.isDeleted ? 1 : 0,
                  'isBGold': item.isBGold ? 1 : 0,
                  'isGIRold': item.isGIRold ? 1 : 0
                }),
        _experimentDataUpdateAdapter = UpdateAdapter(
            database,
            'ExperimentData',
            ['ID', 'IDExperiment', 'version'],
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
                  'isDoseAlreadyInserted': item.isDoseAlreadyInserted ? 1 : 0,
                  'isModifiedBG': item.isModifiedBG ? 1 : 0,
                  'isModifiedGIR': item.isModifiedGIR ? 1 : 0,
                  'modificationTime':
                      _dateTimeConverter.encode(item.modificationTime),
                  'deletionTime': _dateTimeConverter.encode(item.deletionTime),
                  'version': item.version,
                  'isBGinserted': item.isBGinserted ? 1 : 0,
                  'isDeleted': item.isDeleted ? 1 : 0,
                  'isBGold': item.isBGold ? 1 : 0,
                  'isGIRold': item.isGIRold ? 1 : 0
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
            (row['isDoseAlreadyInserted'] as int) != 0,
            (row['isModifiedBG'] as int) != 0,
            (row['isModifiedGIR'] as int) != 0,
            _dateTimeConverter.decode(row['modificationTime'] as int),
            _dateTimeConverter.decode(row['deletionTime'] as int),
            row['version'] as int,
            (row['isBGinserted'] as int) != 0,
            (row['isDeleted'] as int) != 0,
            (row['isBGold'] as int) != 0,
            (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData>> findExperimentDataNotDeleted(
      int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND isDeleted = 0',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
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
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findAllDataOfOneExperiment(int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findLastExperimentDataById(
    int idExperiment,
    int id,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND ID = ?2 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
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
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment, time_tic]);
  }

  @override
  Future<List<ExperimentData?>> findMeasurementByTicNotDeleted(
    int idExperiment,
    int time_tic,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND time_tic = ?2 AND isDeleted=0',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment, time_tic]);
  }

  @override
  Future<ExperimentData?> findLastExperimentDataByIdExp(
      int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<ExperimentData?> findLastExperimentDataByIdExpNotDeletedNotOld(
      int idExperiment) async {
    return _queryAdapter.query(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND isDeleted = 0 AND isBGold = 0 AND isGIRold = 0 ORDER BY ID DESC LIMIT 1',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 ORDER BY ID DESC LIMIT 2',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<List<ExperimentData?>> getLastTwoLinesNotDeletedNotOld(
      int idExperiment) async {
    return _queryAdapter.queryList(
        'SELECT * FROM ExperimentData WHERE IDExperiment = ?1 AND isDeleted = 0 AND isBGold = 0 AND isGIRold = 0 ORDER BY ID DESC LIMIT 2',
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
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
        mapper: (Map<String, Object?> row) => ExperimentData(row['ID'] as int, row['measurements'] as double, _dateTimeConverter.decode(row['time_measurement'] as int), row['IDExperiment'] as int, row['time_tic'] as int, row['suggested_dose'] as double, row['manual_dose'] as double, (row['selectedIsSuggested'] as int) != 0, _dateTimeConverter.decode(row['time_dose'] as int), row['sum_error'] as double, (row['isDoseAlreadyInserted'] as int) != 0, (row['isModifiedBG'] as int) != 0, (row['isModifiedGIR'] as int) != 0, _dateTimeConverter.decode(row['modificationTime'] as int), _dateTimeConverter.decode(row['deletionTime'] as int), row['version'] as int, (row['isBGinserted'] as int) != 0, (row['isDeleted'] as int) != 0, (row['isBGold'] as int) != 0, (row['isGIRold'] as int) != 0),
        arguments: [idExperiment]);
  }

  @override
  Future<void> deleteExperimentDataById(
    int idExperiment,
    int id,
  ) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM ExperimentData WHERE IDExperiment = ?1 AND ID = ?2',
        arguments: [idExperiment, id]);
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

class _$NoteDao extends NoteDao {
  _$NoteDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _noteInsertionAdapter = InsertionAdapter(
            database,
            'Notes',
            (Note item) => <String, Object?>{
                  'noteId': item.noteId,
                  'noteText': item.noteText,
                  'noteTime': _dateTimeConverter.encode(item.noteTime),
                  'IDExperiment': item.IDExperiment,
                  'dataId': item.dataId,
                  'version': item.version,
                  'isLinkedToData': item.isLinkedToData ? 1 : 0
                }),
        _noteUpdateAdapter = UpdateAdapter(
            database,
            'Notes',
            ['noteId'],
            (Note item) => <String, Object?>{
                  'noteId': item.noteId,
                  'noteText': item.noteText,
                  'noteTime': _dateTimeConverter.encode(item.noteTime),
                  'IDExperiment': item.IDExperiment,
                  'dataId': item.dataId,
                  'version': item.version,
                  'isLinkedToData': item.isLinkedToData ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Note> _noteInsertionAdapter;

  final UpdateAdapter<Note> _noteUpdateAdapter;

  @override
  Future<List<Note>> findNotesByExperiment(int experimentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM Notes WHERE IDExperiment = ?1',
        mapper: (Map<String, Object?> row) => Note(
            noteId: row['noteId'] as int?,
            noteText: row['noteText'] as String,
            noteTime: _dateTimeConverter.decode(row['noteTime'] as int),
            IDExperiment: row['IDExperiment'] as int?,
            dataId: row['dataId'] as int?,
            version: row['version'] as int?,
            isLinkedToData: (row['isLinkedToData'] as int) != 0),
        arguments: [experimentId]);
  }

  @override
  Future<List<Note>> findNonLinkedNotesByExperiment(int experimentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM Notes WHERE IDExperiment = ?1 AND isLinkedToData = 0',
        mapper: (Map<String, Object?> row) => Note(
            noteId: row['noteId'] as int?,
            noteText: row['noteText'] as String,
            noteTime: _dateTimeConverter.decode(row['noteTime'] as int),
            IDExperiment: row['IDExperiment'] as int?,
            dataId: row['dataId'] as int?,
            version: row['version'] as int?,
            isLinkedToData: (row['isLinkedToData'] as int) != 0),
        arguments: [experimentId]);
  }

  @override
  Future<List<Note>> findNotesByData(
    int dataId,
    int experimentId,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM Notes WHERE dataId = ?1 AND isLinkedToData = 1 AND IDExperiment = ?2',
        mapper: (Map<String, Object?> row) => Note(noteId: row['noteId'] as int?, noteText: row['noteText'] as String, noteTime: _dateTimeConverter.decode(row['noteTime'] as int), IDExperiment: row['IDExperiment'] as int?, dataId: row['dataId'] as int?, version: row['version'] as int?, isLinkedToData: (row['isLinkedToData'] as int) != 0),
        arguments: [dataId, experimentId]);
  }

  @override
  Future<void> deleteNoteById(int noteId) async {
    await _queryAdapter.queryNoReturn('DELETE FROM Notes WHERE noteId = ?1',
        arguments: [noteId]);
  }

  @override
  Future<List<Note>> findAllGeneralNotes() async {
    return _queryAdapter.queryList(
        'SELECT * FROM Notes WHERE isLinkedToData = 0',
        mapper: (Map<String, Object?> row) => Note(
            noteId: row['noteId'] as int?,
            noteText: row['noteText'] as String,
            noteTime: _dateTimeConverter.decode(row['noteTime'] as int),
            IDExperiment: row['IDExperiment'] as int?,
            dataId: row['dataId'] as int?,
            version: row['version'] as int?,
            isLinkedToData: (row['isLinkedToData'] as int) != 0));
  }

  @override
  Future<void> insertNote(Note note) async {
    await _noteInsertionAdapter.insert(note, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateNote(Note note) async {
    await _noteUpdateAdapter.update(note, OnConflictStrategy.replace);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
