import 'dart:async';

import 'package:another_flushbar/flushbar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/scheduler.dart';
import 'package:gluclas_app/screens/landing_isoiv.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_chart.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_dialog.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso_iv_landing.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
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
import 'package:ml_linalg/linalg.dart';
import 'dart:math';

// This is the landing page, a transition page between the onboarding and the experiment

class UploadFilePage extends StatefulWidget {
  final String pzId;
  final String pzgender;
  final String typeofclamp;
  final int pzage;
  final double pzweight;
  final double pzheight;
  final String pzgroup;

  UploadFilePage({
    required this.pzId,
    required this.pzgender,
    required this.typeofclamp,
    required this.pzage,
    required this.pzweight,
    required this.pzheight,
    required this.pzgroup,
  });

  @override
  _SmoothingPageState createState() => _SmoothingPageState();
}

class _SmoothingPageState extends State<UploadFilePage> {
  late ZoomableController zoomController;
  double? _minTimeValue;

  String? _filePath;
  List<List<dynamic>>? _csvData;
  int counterID = 0;
  List<FlSpot> dataPoints = [];
  String ogtt_curve_string = '';
  String time_string = '';

  static String convertListToString(List<double> list) {
    return list.join(',');
  }

  void _updateMinTimeValue(double minValue) {
    // Aggiorna il valore di _minTimeValue e reimposta il controller
    setState(() {
      _minTimeValue = minValue;
      zoomController = ZoomableController(minTimeValue: _minTimeValue!);
    });
  }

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
          CsvToListConverter().convert(content);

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

  void showLongToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  double truncateToTwoDecimalPlaces(double value) {
    return (value * 100).round() / 100;
  }

  void _showGraphDialog(BuildContext context, DatabaseRepository dbr, int id) {
    if (_csvData == null || _csvData!.length < 2) {
      print('CSV data is null or incomplete (less than two rows)');
      return;
    }

    // Assumiamo che la prima riga contenga i valori OGTT e la seconda i tempi

    List<dynamic> timeValues = _csvData![0];
    List<dynamic> ogttValues = _csvData![1];
    ogttValues = ogttValues.map((v) => v).toList();

    // Genera i punti FlSpot dai valori della riga
    List<FlSpot> dataPoints = [];
    for (int i = 0; i < ogttValues.length; i++) {
      double value = double.tryParse(ogttValues[i].toString()) ?? 0.0;
      double time = double.tryParse(timeValues[i].toString()) ?? 0.0;

      value = truncateToTwoDecimalPlaces(value);
      time = truncateToTwoDecimalPlaces(time);

      dataPoints.add(FlSpot(time.toDouble(), value.toDouble()));
    }

    _minTimeValue = timeValues[0].toDouble();
    _updateMinTimeValue(_minTimeValue!);

    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //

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
                  padding: EdgeInsets.all(screenHeight / 784 * 16.0),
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
                  child: BgChartISODialog(
                    dataPoints: dataPoints,
                    controller: zoomController,
                  ), // Usa la classe originale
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

  Future<void> _proceedToNextScreen(DatabaseRepository dbr, int id) async {
    if (_csvData != null && _csvData?.length == 2) {
      id++;
      List<dynamic> timeValues = _csvData![0];
      List<dynamic> ogttValues = _csvData![1];

      // Convert timeValues to List<double> ensuring the values are convertible
      List<double> convertedTimeValues = timeValues.map((value) {
        if (value is num) {
          return value.toDouble();
        } else {
          // Gestione di un valore non numerico
          print("Valore non numerico trovato in timeValues: $value");
          return 0.0; // O qualsiasi altro valore di fallback
        }
      }).toList();

      // Convert ogttValues to List<double> ensuring the values are convertible
      List<double> truncatedValues = ogttValues.map((value) {
        if (value is num) {
          return truncateToTwoDecimalPlaces(value.toDouble());
        } else {
          print("Valore non numerico trovato in ogttValues: $value");
          return 0.0; // O qualsiasi altro valore di fallback
        }
      }).toList();

      print("truncatedValues $truncatedValues");

      // Convert to string
      time_string = convertListToString(convertedTimeValues);
      ogtt_curve_string = convertListToString(truncatedValues);

      print("time_string $time_string");
      print("ogtt_curve_string $ogtt_curve_string");

      Navigator.of(context).pop(); // Chiudi il dialogo di caricamento

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LandingISOIVPage(
            // Cambia la destinazione
            pzId: widget.pzId,
            pzgender: widget.pzgender,
            pzage: widget.pzage,
            pzweight: widget.pzweight,
            pzheight: widget.pzheight,
            typeofclamp: widget.typeofclamp,
            pzgroup: widget.pzgroup,
            ogtt_curve: ogtt_curve_string,
            time_curve: time_string,
          ),
        ),
      );
    } else {
      _showToast("The CSV file is null or incomplete (less than two rows)");
    }
  }

  List<FlSpot> convertToFlSpots(
      Vector smoothedDataPoints, List<double> newTimes) {
    // Assumi che smoothedDataPoints e newTimes abbiano la stessa lunghezza
    List<FlSpot> flSpots = [];
    for (int i = 0; i < smoothedDataPoints.length; i++) {
      double x = newTimes[i];
      double y = truncateToTwoDecimalPlaces(
          smoothedDataPoints[i]); // Forza il troncamento
      flSpots.add(FlSpot(x, y));
    }
    return flSpots;
  }

  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //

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
                    SizedBox(height: screenHeight / 784 * 20),
                    if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                        widget.typeofclamp == OnboardingStringsIt.isoIV ||
                        widget.typeofclamp == OnboardingStringsDe.isoIV) ...[
                      Center(
                        child: Text(
                          isEnglish
                              ? LandingStringsEn.uploadFile
                              : isItalian
                                  ? LandingStringsIt.uploadFile
                                  : LandingStringsDe.uploadFile,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: GluclasAppThemeData.bigFontSize),
                        ),
                      ),
                      SizedBox(height: screenHeight / 784 * 20),
                      ElevatedButton(
                        onPressed: _pickFile,
                        child: Text(isEnglish
                            ? LandingStringsEn.selectFile
                            : isItalian
                                ? LandingStringsIt.selectFile
                                : LandingStringsDe.selectFile),
                      ),
                      SizedBox(height: screenHeight / 784 * 20),
                      if (_filePath != null)
                        Text(
                          isEnglish
                              ? LandingStringsEn.selectedFile(_filePath)
                              : isItalian
                                  ? LandingStringsIt.selectedFile(_filePath)
                                  : LandingStringsDe.selectedFile(_filePath),
                        )
                    ],
                    SizedBox(height: screenHeight / 784 * 20),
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
                            _proceedToNextScreen(dbr, id);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: CircleBorder(),
                          padding: EdgeInsets.all(screenHeight / 784 * 20),
                        ),
                        child: Icon(Icons.play_arrow,
                            size: screenHeight / 784 * 50,
                            color: GluclasAppThemeData.secondaryColor),
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: screenHeight / 784 * 20),
                    if (widget.typeofclamp == OnboardingStringsEn.isoIV ||
                        widget.typeofclamp == OnboardingStringsIt.isoIV ||
                        widget.typeofclamp == OnboardingStringsDe.isoIV) ...[
                      Center(
                        child: Text(
                          isEnglish
                              ? LandingStringsEn.uploadFile
                              : isItalian
                                  ? LandingStringsIt.uploadFile
                                  : LandingStringsDe.uploadFile,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: GluclasAppThemeData.bigFontSize),
                        ),
                      ),
                      SizedBox(height: screenHeight / 784 * 20),
                      ElevatedButton(
                        onPressed: _pickFile,
                        child: Text(isEnglish
                            ? LandingStringsEn.selectFile
                            : isItalian
                                ? LandingStringsIt.selectFile
                                : LandingStringsDe.selectFile),
                      ),
                      SizedBox(height: screenHeight / 784 * 20),
                      if (_filePath != null)
                        Text(
                          isEnglish
                              ? LandingStringsEn.selectedFile(_filePath)
                              : isItalian
                                  ? LandingStringsIt.selectedFile(_filePath)
                                  : LandingStringsDe.selectedFile(_filePath),
                        )
                    ],
                    SizedBox(height: screenHeight / 784 * 20),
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
                            _proceedToNextScreen(dbr, counterID);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: CircleBorder(),
                          padding: EdgeInsets.all(screenHeight / 784 * 20),
                        ),
                        child: Icon(Icons.play_arrow,
                            size: screenHeight / 784 * 50,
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
