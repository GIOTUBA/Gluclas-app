import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/entities/note.dart';

class DatabaseRepository extends ChangeNotifier {
  final AppDatabase database;

  DatabaseRepository({required this.database});

  // Insert methods for ExperimentInfo  -> LANDING PAGE
  Future<void> insertExperimentInfo(ExperimentInfo experimentInfo) async {
    await database.experimentInfoDao.insertExperimentInfo(experimentInfo);
    notifyListeners();
  }

  // Note insertion
  Future<void> insertNote(Note note) async {
    await database.noteDao.insertNote(note);
    notifyListeners();
  }

  // Find notes by experiment ID
  Future<List<Note>> findNotesByExperiment(int experimentId) async {
    return await database.noteDao.findNotesByExperiment(experimentId);
  }

  Future<List<Note>> findNonLinkedNotesByExperiment(int experimentId) async {
    return await database.noteDao.findNonLinkedNotesByExperiment(experimentId);
  }

  // Find notes by data ID
  Future<List<Note>> findNotesByData(int dataId, int experimentId) async {
    return await database.noteDao.findNotesByData(dataId, experimentId);
  }

  // Find general notes (not linked to specific data)
  Future<List<Note>> findAllGeneralNotes() async {
    return await database.noteDao.findAllGeneralNotes();
  }

  // Delete a specific note by its ID
  Future<void> deleteNoteById(int noteId) async {
    await database.noteDao.deleteNoteById(noteId);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    await database.noteDao.updateNote(note);
    notifyListeners();
  }

  // Existing methods for ExperimentInfo
  Future<int?> findLastExperimentId() async {
    int? id = await database.experimentInfoDao.findLastExperimentId();
    return id!;
  }

  Future<ExperimentInfo?> findOneExperiment(int id) async {
    final results = await database.experimentInfoDao.findOneExperiment(id);
    return results;
  }

  Future<List<ExperimentInfo?>> findAllExperiment() async {
    List<ExperimentInfo?> results =
        await database.experimentInfoDao.findAllExperiment();
    return results;
  }

  // Existing methods for ExperimentData
  Future<void> insertExperimentData(ExperimentData experimentData) async {
    await database.experimentDataDao.insertExperimentData(experimentData);
    notifyListeners();
  }

  Future<List<ExperimentData>> findExperimentData(int idExperiment) async {
    return await database.experimentDataDao.findExperimentData(idExperiment);
  }

  Future<List<ExperimentData>> findExperimentDataNotDeleted(
      int idExperiment) async {
    return await database.experimentDataDao
        .findExperimentDataNotDeleted(idExperiment);
  }

  Future<int?> findLastExperimentDataId(int idExperiment) async {
    int? id =
        await database.experimentDataDao.findLastExperimentDataId(idExperiment);
    return id;
  }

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

  Future<ExperimentData?> findLastExperimentDataByIdExp(
      int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataByIdExp(idExperiment);
    return results;
  }

  Future<ExperimentData?> findLastExperimentDataByIdExpNotDeletedNotOld(
      int idExperiment) async {
    final results = await database.experimentDataDao
        .findLastExperimentDataByIdExpNotDeletedNotOld(idExperiment);
    return results;
  }

  Future<List<ExperimentData?>> getLastTwoLines(int idExperiment) async {
    return await database.experimentDataDao.getLastTwoLines(idExperiment);
  }

  Future<List<ExperimentData?>> getLastTwoLinesNotDeletedNotOld(
      int idExperiment) async {
    return await database.experimentDataDao
        .getLastTwoLinesNotDeletedNotOld(idExperiment);
  }

  Future<List<int>> getStoppedExperimentIDs() async {
    return await database.experimentInfoDao.findStoppedExperimentIDs();
  }

  Future<List<int>> getActiveExperimentIDs() async {
    return await database.experimentInfoDao.findActiveExperimentIDs();
  }

  Future<void> stopExperiment(int idExperiment) async {
    ExperimentInfo? experimentInfo =
        await database.experimentInfoDao.findOneExperiment(idExperiment);

    if (experimentInfo != null && !experimentInfo.stopped) {
      experimentInfo.stopped = true;
      await database.experimentInfoDao.updateOneExperiment(experimentInfo);
      notifyListeners();
    }
  }

  Future<void> deleteStoppedExperiment(int experimentID) async {
    await database.experimentDataDao.deleteExperimentData(experimentID);
    await database.experimentInfoDao.deleteStoppedExperiment(experimentID);
  }

  Future<List<ExperimentData>> findExperimentDataWithoutWrongDose(
      int idExperiment) async {
    return await database.experimentDataDao
        .findExperimentDataWithoutWrongDose(idExperiment);
  }

  Future<void> deleteSingleExperimentData(int idExperiment, int id) async {
    await database.experimentDataDao.deleteExperimentDataById(idExperiment, id);
  }
}
