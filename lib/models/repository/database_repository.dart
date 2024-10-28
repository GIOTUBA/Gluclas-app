import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/models/entities/entities.dart';

class DatabaseRepository extends ChangeNotifier {
  //The state of the database is just the AppDatabase
  final AppDatabase database;

  //Default constructor
  DatabaseRepository({required this.database});

  // Insert methods for ExperimentInfo  -> LANDING PAGE
  Future<void> insertExperimentInfo(ExperimentInfo experimentInfo) async {
    await database.experimentInfoDao.insertExperimentInfo(experimentInfo);
    notifyListeners();
  }

  // find last experiment ID -> LANDING PAGE
  Future<int?> findLastExperimentId() async {
    int? id = await database.experimentInfoDao.findLastExperimentId();
    return id!;
  }

  // find the experiment info with the experiment ID -> EXPERIMENT PAGE
  Future<ExperimentInfo?> findOneExperiment(int id) async {
    final results = await database.experimentInfoDao.findOneExperiment(id);
    return results;
  }

  // find all the experiment info -> LANDING PAGE
  Future<List<ExperimentInfo?>> findAllExperiment() async {
    List<ExperimentInfo?> results =
        await database.experimentInfoDao.findAllExperiment();
    return results;
  }

  // Insert methods for ExperimentData -> EXPERIMENT PAGE (DIALOGS)
  Future<void> insertExperimentData(ExperimentData experimentData) async {
    await database.experimentDataDao.insertExperimentData(experimentData);
    notifyListeners();
  }

  // find the experiment data for one experiment -> CHARTS
  Future<List<ExperimentData>> findExperimentData(int idExperiment) async {
    return await database.experimentDataDao.findExperimentData(idExperiment);
  }

  Future<List<ExperimentData>> findExperimentDataNotDeleted(
      int idExperiment) async {
    return await database.experimentDataDao
        .findExperimentDataNotDeleted(idExperiment);
  }

  // find the last experiment data ID -> EXPERIMENT PAGE
  Future<int> findLastExperimentDataId(int idExperiment) async {
    int? id =
        await database.experimentDataDao.findLastExperimentDataId(idExperiment);
    return id!;
  }

  // find the last experiment data by ID -> EXPERIMENT PAGE
  Future<ExperimentData?> findLastExperimentDataById(
      int idExperiment, int id) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataById(idExperiment, id);
    return results;
  }

  // update the experiment data -> EXPERIMENT PAGE (DOSE DIALOG)
  Future<void> updateExperimentData(ExperimentData experimentData) async {
    database.experimentDataDao.updateExperimentData(experimentData);
    notifyListeners();
  }

  // find experiment data with the time_tic -> EXPERIMENT PAGE (MEASUREMENT DIALOG)
  Future<List<ExperimentData?>> findMeasurementByTic(
      int idExperiment, int time_tic) async {
    return await database.experimentDataDao
        .findMeasurementByTic(idExperiment, time_tic);
  }

  Future<List<ExperimentData?>> findMeasurementByTicNotDeleted(
      int idExperiment, int time_tic) async {
    return await database.experimentDataDao
        .findMeasurementByTicNotDeleted(idExperiment, time_tic);
  }

  // find the last experiment data by ID experiment -> EXPERIMENT PAGE
  Future<ExperimentData?> findLastExperimentDataByIdExp(
      int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataByIdExp(idExperiment);
    return results;
  }

  Future<ExperimentData?> findLastExperimentDataByIdExpNotDeleted(
      int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataByIdExpNotDeleted(idExperiment);
    return results;
  }

  // find the last two experiment data -> EXPERIMENT PAGE (DOSE DIALOG)
  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment) async {
    return await database.experimentDataDao.getLastTwoLines(idExperiment);
  }

  // find the stopped experiment IDs -> HOME PAGE
  Future<List<int>> getStoppedExperimentIDs() async {
    return await database.experimentInfoDao.findStoppedExperimentIDs();
  }

  // find the active experiment IDs -> HOME PAGE
  Future<List<int>> getActiveExperimentIDs() async {
    return await database.experimentInfoDao.findActiveExperimentIDs();
  }

  // changes the experiment from active to stopped -> CONFIRMATION DIALOGS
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

  // delete the stopped experiment -> HOME PAGE
  Future<void> deleteStoppedExperiment(int experimentID) async {
    // Elimina i dati associati all'esperimento dalla tabella ExperimentData
    await database.experimentDataDao.deleteExperimentData(experimentID);

    // Elimina l'esperimento stoppato dalla tabella ExperimentInfo
    await database.experimentInfoDao.deleteStoppedExperiment(experimentID);
  }

  // find the experiment data where the dose is inserted-> CHARTS
  Future<List<ExperimentData>> findExperimentDataWithoutWrongDose(
      int idExperiment) async {
    return await database.experimentDataDao
        .findExperimentDataWithoutWrongDose(idExperiment);
  }

  Future<void> deleteSingleExperimentData(int idExperiment, int id) async {
    await database.experimentDataDao.deleteExperimentDataById(idExperiment, id);
  }
}
