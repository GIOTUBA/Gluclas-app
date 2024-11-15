import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/entities/note.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

class ResumeExperimentPage extends StatefulWidget {
  const ResumeExperimentPage({Key? key}) : super(key: key);

  @override
  _ResumeExperimentPageState createState() => _ResumeExperimentPageState();
}

class _ResumeExperimentPageState extends State<ResumeExperimentPage> {
  Future<void> _resumeExperiment(BuildContext context) async {
    // Seleziona il file CSV
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null) {
      String fileName = result.files.single.name;

      // Controlla se il nome del file corrisponde al formato "CompleteDatabaseN.csv"
      if (!RegExp(r'^CompleteDatabase\d+\.csv$').hasMatch(fileName)) {
        Fluttertoast.showToast(
          msg: "Please upload a 'CompleteDatabase' file.",
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return; // Esci dalla funzione se il nome del file non è valido
      }
      File file = File(result.files.single.path!);

      // Leggi i dati dal file CSV
      String csvContent = await file.readAsString();
      List<List<dynamic>> csvData =
          const CsvToListConverter(fieldDelimiter: ';').convert(csvContent);

      print("csvData: $csvData");

      // Ottieni un riferimento al DatabaseRepository
      var databaseRepository =
          Provider.of<DatabaseRepository>(context, listen: false);

      int experimentId = int.parse(csvData
          .firstWhere(
            (row) => row[0] == 'ExperimentInfo' && row[1] == 'ID',
          )[2]
          .toString());

      ExperimentInfo? existingExperiment =
          await databaseRepository.findOneExperiment(experimentId);

      if (existingExperiment != null) {
        Fluttertoast.showToast(
          msg: "Experiment with ID $experimentId already exists.",
          toastLength: Toast.LENGTH_SHORT,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return; // Esci dalla funzione per impedire la navigazione
      }

      // Popola il database con i dati dal CSV
      await _populateDatabase(csvData, databaseRepository, context);

      Fluttertoast.showToast(
        msg: "Experiment resumed successfully!",
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: GluclasAppThemeData.secondaryColor,
        textColor: Colors.white,
      );

      bool isStopped = csvData
              .firstWhere(
                (row) => row[0] == 'ExperimentInfo' && row[1] == 'stopped',
              )[2]
              .toString() ==
          'true';
      if (isStopped) {
        Navigator.pushNamed(context, ExperimentStopped.routename);
      } else {
        Navigator.pushNamed(context, Experiment.routename);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Upload a "CompleteDatabase" file to resume the ongoing experiment. Use this option only if you were using the app on another device, or if the app completely crashed and you cannot resume the experiment via the "ongoing experiments" button .',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _resumeExperiment(context),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.upload_file, color: GluclasAppThemeData.textColor),
                  const SizedBox(width: 10),
                  Text(
                    "Resume Experiment",
                    style: const TextStyle(
                      color: GluclasAppThemeData.textColor,
                      fontSize: GluclasAppThemeData.smallFontSize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _populateDatabase(List<List<dynamic>> csvData,
      DatabaseRepository databaseRepository, BuildContext context) async {
    ExperimentInfo? experimentInfo;
    List<ExperimentData> experimentDataList = [];
    List<Note> notesList = [];

    Map<String, dynamic> experimentInfoFields = {};
    Map<String, dynamic> experimentDataFields = {};
    Map<String, dynamic> noteFields = {};

    for (var row in csvData) {
      if (row.length < 3) {
        print("Riga incompleta nel CSV, ignorata: $row");
        continue;
      }

      String tableName = row[0];
      String field = row[1];
      dynamic value = row[2];

      if (tableName == 'ExperimentInfo') {
        experimentInfoFields[field] = value;
      } else if (tableName == 'ExperimentData') {
        experimentDataFields[field] = value;

        if (field == 'isDeleted') {
          try {
            ExperimentData experimentData = ExperimentData(
              int.parse(experimentDataFields['ID'].toString()),
              double.parse(experimentDataFields['measurements'].toString()),
              DateTime.parse(
                  experimentDataFields['time_measurement'].toString()),
              int.parse(experimentDataFields['IDExperiment'].toString()),
              int.parse(experimentDataFields['time_tic'].toString()),
              double.parse(experimentDataFields['suggested_dose'].toString()),
              double.parse(experimentDataFields['manual_dose'].toString()),
              experimentDataFields['selectedIsSuggested'].toString() == 'true',
              DateTime.parse(experimentDataFields['time_dose'].toString()),
              double.parse(experimentDataFields['sum_error'].toString()),
              experimentDataFields['isDoseAlreadyInserted'].toString() ==
                  'true',
              experimentDataFields['isModifiedBG'].toString() == 'true',
              experimentDataFields['isModifiedGIR'].toString() == 'true',
              DateTime.parse(
                  experimentDataFields['modificationTime'].toString()),
              DateTime.parse(experimentDataFields['deletionTime'].toString()),
              int.parse(experimentDataFields['version'].toString()),
              experimentDataFields['isBGinserted'].toString() == 'true',
              experimentDataFields['isDeleted'].toString() == 'true',
              experimentDataFields['isBGold'].toString() == 'true',
              experimentDataFields['isGIRold'].toString() == 'true',
            );
            experimentDataList.add(experimentData);
          } catch (e) {
            print("Errore nel parsing di ExperimentData: $e");
          }
          experimentDataFields.clear();
        }
      } else if (tableName == 'Notes') {
        noteFields[field] = value;

        if (field == 'isLinkedToData') {
          try {
            Note note = Note(
              noteId: noteFields['noteId'] != null
                  ? int.tryParse(noteFields['noteId'].toString())
                  : null,
              noteText: noteFields['noteText'].toString(),
              noteTime: DateTime.parse(noteFields['noteTime'].toString()),
              IDExperiment: noteFields['IDExperiment'] != null
                  ? int.tryParse(noteFields['IDExperiment'].toString())
                  : null,
              dataId: noteFields['dataId'] != null
                  ? int.tryParse(noteFields['dataId'].toString())
                  : null,
              version: noteFields['version'] != null
                  ? int.tryParse(noteFields['version'].toString())
                  : null,
              isLinkedToData: noteFields['isLinkedToData'].toString() == 'true',
            );
            notesList.add(note);
          } catch (e) {
            print("Errore nel parsing di Note: $e");
          }
          noteFields.clear();
        }
      }
    }

    // Controlla se esiste già un esperimento con questo ID
    int experimentId = int.parse(experimentInfoFields['ID'].toString());

    // Inserisci ExperimentInfo
    if (experimentInfoFields.isNotEmpty) {
      experimentInfo = ExperimentInfo(
        experimentId,
        experimentInfoFields['pzId'].toString(),
        experimentInfoFields['pzgender'].toString(),
        int.parse(experimentInfoFields['ticGlobal'].toString()),
        DateTime.parse(experimentInfoFields['tStart'].toString()),
        experimentInfoFields['stopped'].toString() == 'true',
        int.parse(experimentInfoFields['pzage'].toString()),
        double.parse(experimentInfoFields['pzweight'].toString()),
        double.parse(experimentInfoFields['pzheight'].toString()),
        experimentInfoFields['typeofclamp'].toString(),
        experimentInfoFields['pzgroup'].toString(),
        experimentInfoFields['ogtt_curve'].toString(),
        experimentInfoFields['time_curve'].toString(),
        double.parse(experimentInfoFields['glucose_concentration'].toString()),
      );
      await databaseRepository.insertExperimentInfo(experimentInfo);
    }

    // Inserisci ExperimentData e Note
    for (var data in experimentDataList) {
      await databaseRepository.insertExperimentData(data);
    }

    for (var note in notesList) {
      await databaseRepository.insertNote(note);
    }

    Provider.of<Preferences>(context, listen: false).setIsFirstRun(false);
    Provider.of<Preferences>(context, listen: false).saveIsExperiment(true);
    Provider.of<Preferences>(context, listen: false)
        .saveIdExperiment(int.parse(experimentInfoFields['ID'].toString()));
    Provider.of<Preferences>(context, listen: false).setSuggestionOn(false);
  }
}

// Classe helper per creare un client autenticato
class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
