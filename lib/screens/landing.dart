import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_40g_chart.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso_iv_landing.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Import the fluttertoast package

// This is the landing page, a transition page between the onboarding and the experiment

class LandingPage extends StatefulWidget {
  final String pzId;
  final String pzgender;
  final String typeofclamp;
  final int pzage;
  final int pzweight;
  final int pzheight;
  final String pzgroup;

  LandingPage({
    required this.pzId,
    required this.pzgender,
    required this.typeofclamp,
    required this.pzage,
    required this.pzweight,
    required this.pzheight,
    required this.pzgroup,
  });

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  String? _filePath;
  List<List<dynamic>>? _csvData;
  int counterID = 0;
  List<FlSpot> dataPoints = [];

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null) {
      setState(() {
        _filePath = result.files.single.path;
      });
      _readFile();
    }
  }

  Future<void> _readFile() async {
    if (_filePath == null) return;

    try {
      final file = File(_filePath!);
      String content = await file.readAsString();

      List<List<dynamic>> rowsAsListOfValues =
          const CsvToListConverter().convert(content);

      if (rowsAsListOfValues.length >= 2) {
        setState(() {
          _csvData = rowsAsListOfValues;
        });

        print(rowsAsListOfValues);
      } else {
        print('CSV file must have at least two rows (values and times).');
      }
    } catch (e) {
      print('Error reading the file: $e');
    }
  }

  void _insertExperimentInfo(DatabaseRepository dbr, int experimentId) {
    if (_csvData != null && _csvData!.length >= 2) {
      try {
        // Assumiamo che la prima riga contenga i valori OGTT e la seconda i tempi
        List<dynamic> timeValues = _csvData![0];
        List<dynamic> ogttValues = _csvData![1];

        // Parse the values as doubles
        List<double> ogttCurve =
            ogttValues.map((value) => double.parse(value.toString())).toList();
        List<double> timeCurve =
            timeValues.map((value) => double.parse(value.toString())).toList();

        // Convert the lists to strings to store in the database
        String ogttCurveStr = ExperimentInfo.convertListToString(ogttCurve);
        String timeCurveStr = ExperimentInfo.convertListToString(timeCurve);

        ExperimentInfo experimentInfo = ExperimentInfo(
          experimentId,
          widget.pzId,
          widget.pzgender,
          0,
          DateTime.now(),
          false,
          widget.pzage,
          widget.pzweight,
          widget.pzheight,
          widget.typeofclamp,
          widget.pzgroup,
          ogttCurveStr, // Store OGTT curve as string
          timeCurveStr, // Store time points as string
        );

        dbr.insertExperimentInfo(experimentInfo);
      } catch (e) {
        print('Error processing the CSV data: $e');
      }
    } else {
      // Insert default data if no CSV data is present
      ExperimentInfo experimentInfo = ExperimentInfo(
        experimentId,
        widget.pzId,
        widget.pzgender,
        0,
        DateTime.now(),
        false,
        widget.pzage,
        widget.pzweight,
        widget.pzheight,
        widget.typeofclamp,
        widget.pzgroup,
        '', // No OGTT curve data
        '', // No time curve data
      );

      dbr.insertExperimentInfo(experimentInfo);
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: GluclasAppThemeData.errorColor,
      textColor: GluclasAppThemeData.tertiaryColor,
      fontSize: GluclasAppThemeData.smallFontSize,
    );
  }

  void _showGraphDialog(BuildContext context, DatabaseRepository dbr, int id) {
    if (_csvData == null || _csvData!.length < 2) {
      print('CSV data is null or incomplete (less than two rows)');
      return;
    }

    // Assumiamo che la prima riga contenga i valori OGTT e la seconda i tempi

    List<dynamic> timeValues = _csvData![0];
    List<dynamic> ogttValues = _csvData![1];

    // Genera i punti FlSpot dai valori della riga
    List<FlSpot> dataPoints = [];
    for (int i = 0; i < ogttValues.length; i++) {
      double value = double.tryParse(ogttValues[i].toString()) ?? 0.0;
      double time = double.tryParse(timeValues[i].toString()) ?? 0.0;
      dataPoints.add(FlSpot(time, value));
    }

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            width: 500, // Imposta la larghezza del dialogo
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    Provider.of<LanguageProvider>(context, listen: false)
                                .currentLanguage ==
                            'en'
                        ? LandingStringsEn.ogttCurve
                        : Provider.of<LanguageProvider>(context, listen: false)
                                    .currentLanguage ==
                                'it'
                            ? LandingStringsIt.ogttCurve
                            : LandingStringsDe.ogttCurve,
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                Container(
                  height: 300,
                  width: 280,
                  // width: double
                  // .infinity, // Imposta la larghezza al massimo disponibile
                  child: BgChartISOLanding(
                      dataPoints: dataPoints), // Usa la classe originale
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Chiudi il dialogo
                      },
                      child: Text(
                        Provider.of<LanguageProvider>(context, listen: false)
                                    .currentLanguage ==
                                'en'
                            ? LandingStringsEn.cancel
                            : Provider.of<LanguageProvider>(context,
                                            listen: false)
                                        .currentLanguage ==
                                    'it'
                                ? LandingStringsIt.cancel
                                : LandingStringsDe.cancel,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Chiudi il dialogo
                        _proceedToNextScreen(
                            dbr, id); // Procedi con l'azione di conferma
                      },
                      child: Text(
                        Provider.of<LanguageProvider>(context, listen: false)
                                    .currentLanguage ==
                                'en'
                            ? LandingStringsEn.confirm
                            : Provider.of<LanguageProvider>(context,
                                            listen: false)
                                        .currentLanguage ==
                                    'it'
                                ? LandingStringsIt.confirm
                                : LandingStringsDe.confirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _proceedToNextScreen(DatabaseRepository dbr, int id) {
    id++;
    _insertExperimentInfo(dbr, id);

    Provider.of<Preferences>(context, listen: false).setIsFirstRun(true);
    Provider.of<Preferences>(context, listen: false).saveIsExperiment(true);
    Provider.of<Preferences>(context, listen: false).saveIdExperiment(id);
    Provider.of<Preferences>(context, listen: false).setSuggestionOn(false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => Experiment(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Center(
        child: Consumer<DatabaseRepository>(builder: (context, dbr, child) {
          return FutureBuilder(
            future: dbr.findLastExperimentId(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int id = snapshot.data!;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        isEnglish
                            ? LandingStringsEn.whenReady
                            : isItalian
                                ? LandingStringsIt.whenReady
                                : LandingStringsDe.whenReady,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.bigFontSize),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                        widget.typeofclamp == OnboardingStringsIt.isoIV ||
                        widget.typeofclamp == OnboardingStringsDe.isoIV) ...[
                      Text(
                        isEnglish
                            ? LandingStringsEn.uploadFile
                            : isItalian
                                ? LandingStringsIt.uploadFile
                                : LandingStringsDe.uploadFile,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.mediumFontSize),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _pickFile,
                        child: Text(isEnglish
                            ? LandingStringsEn.selectFile
                            : isItalian
                                ? LandingStringsIt.selectFile
                                : LandingStringsDe.selectFile),
                      ),
                      const SizedBox(height: 20),
                      if (_filePath != null)
                        Text(
                          isEnglish
                              ? LandingStringsEn.selectedFile(_filePath)
                              : isItalian
                                  ? LandingStringsIt.selectedFile(_filePath)
                                  : LandingStringsDe.selectedFile(_filePath),
                        )
                    ],
                    const SizedBox(height: 20),
                    Center(
                      child: OutlinedButton(
                        onPressed: () {
                          if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                              widget.typeofclamp == OnboardingStringsIt.isoIV ||
                              widget.typeofclamp == OnboardingStringsDe.isoIV) {
                            if (_filePath == null) {
                              _showToast(isEnglish
                                  ? "Please upload a file before proceeding."
                                  : isItalian
                                      ? "Si prega di caricare un file prima di procedere."
                                      : "Bitte laden Sie eine Datei hoch, bevor Sie fortfahren.");
                              return;
                            } else {
                              _showGraphDialog(context, dbr,
                                  id); // Mostra il dialogo con il grafico
                            }
                          } else {
                            // Set default values for non-isoIV clamps
                            _csvData = [
                              [0.0] // Default OGTT curve data
                            ];
                            _proceedToNextScreen(dbr, id);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(20),
                        ),
                        child: const Icon(Icons.play_arrow,
                            size: 50,
                            color: GluclasAppThemeData.secondaryColor),
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        isEnglish
                            ? LandingStringsEn.whenReady
                            : isItalian
                                ? LandingStringsIt.whenReady
                                : LandingStringsDe.whenReady,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.bigFontSize),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                        widget.typeofclamp == OnboardingStringsIt.isoIV ||
                        widget.typeofclamp == OnboardingStringsDe.isoIV) ...[
                      Text(
                        isEnglish
                            ? LandingStringsEn.uploadFile
                            : isItalian
                                ? LandingStringsIt.uploadFile
                                : LandingStringsDe.uploadFile,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.mediumFontSize),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _pickFile,
                        child: Text(isEnglish
                            ? LandingStringsEn.selectFile
                            : isItalian
                                ? LandingStringsIt.selectFile
                                : LandingStringsDe.selectFile),
                      ),
                      const SizedBox(height: 20),
                      if (_filePath != null)
                        Text(isEnglish
                            ? LandingStringsEn.selectedFile(_filePath)
                            : isItalian
                                ? LandingStringsIt.selectedFile(_filePath)
                                : LandingStringsDe.selectedFile(_filePath)),
                    ],
                    const SizedBox(height: 20),
                    Center(
                      child: OutlinedButton(
                        onPressed: () {
                          if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                              widget.typeofclamp == OnboardingStringsIt.isoIV ||
                              widget.typeofclamp == OnboardingStringsDe.isoIV) {
                            if (_filePath == null) {
                              _showToast(isEnglish
                                  ? "Please upload a file before proceeding."
                                  : isItalian
                                      ? "Si prega di caricare un file prima di procedere."
                                      : "Bitte laden Sie eine Datei hoch, bevor Sie fortfahren.");
                              return;
                            } else {
                              _showGraphDialog(context, dbr,
                                  counterID); // Mostra il dialogo con il grafico
                            }
                          } else {
                            // Set default values for non-isoIV clamps
                            _csvData = [
                              [0.0] // Default OGTT curve data
                            ];
                            _proceedToNextScreen(dbr, counterID);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(20),
                        ),
                        child: const Icon(Icons.play_arrow,
                            size: 50,
                            color: GluclasAppThemeData.secondaryColor),
                      ),
                    ),
                  ],
                );
              }
            },
          );
        }),
      ),
    );
  }
}
