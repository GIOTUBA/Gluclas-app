import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:csv/csv.dart';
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

      if (rowsAsListOfValues.isNotEmpty) {
        setState(() {
          _csvData = rowsAsListOfValues;
        });

        print(rowsAsListOfValues);
      } else {
        print('CSV file is empty.');
      }
    } catch (e) {
      print('Error reading the file: $e');
    }
  }

  void _insertExperimentInfo(DatabaseRepository dbr, int experimentId) {
    if (_csvData != null && _csvData!.isNotEmpty) {
      try {
        // Assuming the CSV file has a single row
        List<dynamic> firstRow = _csvData!.first;

        // Parse the values as doubles
        List<double> ogttCurve =
            firstRow.map((value) => double.parse(value.toString())).toList();

        String ogttCurveStr = ExperimentInfo.convertListToString(ogttCurve);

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
          ogttCurveStr,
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
                            }
                          } else {
                            // Set default values for non-isoIV clamps
                            _csvData = [
                              [0.0] // Default OGTT curve data
                            ];
                          }

                          id++;
                          _insertExperimentInfo(dbr, id);

                          prefs.setIsFirstRun(true);
                          prefs.saveIsExperiment(true);
                          prefs.saveIdExperiment(id);
                          prefs.setSuggestionOn(false);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const Experiment()),
                          );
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
                            }
                          } else {
                            // Set default values for non-isoIV clamps
                            _csvData = [
                              [0.0] // Default OGTT curve data
                            ];
                          }

                          counterID++;
                          _insertExperimentInfo(dbr, counterID);

                          prefs.setIsFirstRun(true);
                          prefs.saveIsExperiment(true);
                          prefs.saveIdExperiment(counterID);
                          prefs.setSuggestionOn(false);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Experiment()),
                          );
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
