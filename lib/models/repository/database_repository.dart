import 'dart:convert';
import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/entities/ogtt_curve.dart';

class DatabaseRepository extends ChangeNotifier {
  //The state of the database is just the AppDatabase
  final AppDatabase database;

  int totalSteps = 0;
  late DateTime firstFetch = DateTime(1600);
  late DateTime lastFetch = DateTime(1600);
  int triggerInfo = 8000;

  //initializzation flag
  bool doneInit = false;

  //Default constructor
  DatabaseRepository({required this.database}) {}

  // Insert methods for ExperimentInfo
  Future<void> insertExperimentInfo(ExperimentInfo experimentInfo) async {
    await database.experimentInfoDao.insertExperimentInfo(experimentInfo);
    notifyListeners();
  }

  Future<int> findLastExperimentId() async {
    int? id = await database.experimentInfoDao.findLastExperimentId();
    return id!;
  }

  Future<ExperimentInfo?> findOneExperiment(int id) async {
    final results = await database.experimentInfoDao.findOneExperiment(id);
    return results;
  }

  Future<List<int>> findAllExperimentID() async {
    List<int> results = await database.experimentInfoDao.findAllExperimentID();
    return results;
  }

  Future<List<ExperimentInfo?>> findAllExperiment() async {
    List<ExperimentInfo?> results =
        await database.experimentInfoDao.findAllExperiment();
    return results;
  }

  // Insert methods for ExperimentData
  Future<void> insertExperimentData(ExperimentData experimentData) async {
    await database.experimentDataDao.insertExperimentData(experimentData);
    notifyListeners();
  }

  Future<List<ExperimentData>> findExperimentData(int idExperiment) async {
    return await database.experimentDataDao.findExperimentData(idExperiment);
  }

  Future<int> findLastExperimentDataId(int idExperiment) async {
    int? id =
        await database.experimentDataDao.findLastExperimentDataId(idExperiment);
    return id!;
  }

  Future<ExperimentData?> findLastDataOfOneExperiment(int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastDataOfOneExperiment(idExperiment);
    return results;
  }

  Future<ExperimentData?> findAllDataOfOneExperiment(int idExperiment) async {
    final results = await database.experimentDataDao
        .findAllDataOfOneExperiment(idExperiment);
    return results;
  }

  // Insert methods for OgttCurve
  Future<void> saveOgttCurve(int experimentId, List<double> curveData) async {
    String curveDataJson = jsonEncode(curveData);
    await database.ogttCurveDao
        .insertOgttCurve(OgttCurve(0, experimentId, curveDataJson));
    notifyListeners();
  }

  Future<List<double>?> getOgttCurve(int experimentId) async {
    OgttCurve? curve =
        await database.ogttCurveDao.findCurveByExperimentId(experimentId);
    if (curve != null) {
      List<dynamic> curveDataList = jsonDecode(curve.curveData);
      return curveDataList.cast<double>();
    }
    return null;
  }

  //DATA
  Future<ExperimentData?> findLastExperimentDataById(
      int idExperiment, int id) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataById(idExperiment, id);
    return results;
  }

  Future<void> updateExperimentData(ExperimentData experimentData) async {
    database.experimentDataDao.updateExperimentData(experimentData);
    notifyListeners();
  }

  Future<int> updateExperimentInfoTIC(ExperimentInfo experimentInfo) async {
    experimentInfo.ticGlobal = experimentInfo.ticGlobal + 5;
    database.experimentInfoDao.updateOneExperiment(experimentInfo);
    notifyListeners();
    return experimentInfo.ticGlobal;
  }

  Future<int> updateExperimentInfoTIC_new(
      ExperimentInfo experimentInfo, int tic) async {
    experimentInfo.ticGlobal = tic;
    database.experimentInfoDao.updateOneExperiment(experimentInfo);
    notifyListeners();
    return experimentInfo.ticGlobal;
  }

  Future<int> findOneExperimentInfoTIC(int idExperiment) async {
    int? ticGlobal =
        await database.experimentInfoDao.findOneExperimentInfoTIC(idExperiment);
    return ticGlobal!;
  }

  Future<List<double?>> getLastTwoMeasurementValues(int idExperiment) async {
    return await database.experimentDataDao
        .getLastTwoMeasurementValues(idExperiment);
  }

  Future<List<ExperimentData?>> findMeasurementByTic(
      int idExperiment, int time_tic) async {
    return await database.experimentDataDao
        .findMeasurementByTic(idExperiment, time_tic);
  }

  Future<ExperimentData?> findLastExperimentDataByIdExp(
      int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataByIdExp(idExperiment);
    return results;
  }

  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment) async {
    return await database.experimentDataDao.getLastTwoLines(idExperiment);
  }

  Future<List<int>> getStoppedExperimentIDs() async {
    return await database.experimentInfoDao.findStoppedExperimentIDs();
  }

  Future<List<int>> getActiveExperimentIDs() async {
    return await database.experimentInfoDao.findActiveExperimentIDs();
  }

  Future<void> stopExperiment(int idExperiment) async {
    // Trova l'esperimento con l'ID specificato
    ExperimentInfo? experimentInfo =
        await database.experimentInfoDao.findOneExperiment(idExperiment);

    // Se l'esperimento esiste e non è già fermato
    if (experimentInfo != null && !experimentInfo.stopped) {
      // Imposta la variabile 'stopped' su 'true'
      experimentInfo.stopped = true;

      // Aggiorna l'esperimento nel database
      await database.experimentInfoDao.updateOneExperiment(experimentInfo);

      // Notifica i listener che i dati sono cambiati
      notifyListeners();
    }
  }

  Future<void> deleteStoppedExperiment(int experimentID) async {
    // Elimina i dati associati all'esperimento dalla tabella ExperimentData
    await database.experimentDataDao.deleteExperimentData(experimentID);

    // Elimina l'esperimento stoppato dalla tabella ExperimentInfo
    await database.experimentInfoDao.deleteStoppedExperiment(experimentID);
  }

  Future<List<ExperimentData>> findExperimentDataWithoutWrongDose(
      int idExperiment) async {
    return await database.experimentDataDao
        .findExperimentDataWithoutWrongDose(idExperiment);
  }
}
