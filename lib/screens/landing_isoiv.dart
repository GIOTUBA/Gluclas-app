import 'dart:async';

import 'package:another_flushbar/flushbar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_chart.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_dialog.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso_iv_landing.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:googleapis/drive/v3.dart' as drive;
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

import 'package:shared_preferences/shared_preferences.dart';

// This is the landing page, a transition page between the onboarding and the experiment

class LandingISOIVPage extends StatefulWidget {
  final String pzId;
  final String pzgender;
  final String typeofclamp;
  final int pzage;
  final double pzweight;
  final double pzheight;
  final String pzgroup;
  final String ogtt_curve;
  final String time_curve;

  LandingISOIVPage({
    required this.pzId,
    required this.pzgender,
    required this.typeofclamp,
    required this.pzage,
    required this.pzweight,
    required this.pzheight,
    required this.pzgroup,
    required this.ogtt_curve,
    required this.time_curve,
  });

  @override
  _LandingISOIVPageState createState() => _LandingISOIVPageState();
}

class _LandingISOIVPageState extends State<LandingISOIVPage> {
  List<List<dynamic>>? _csvData;
  int counterID = 0;
  List<FlSpot> dataPoints = [];
  ZoomableController zoomController = ZoomableController();
  GoogleSignInAccount? _googleUser;
  GoogleSignInAuthentication? _googleAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveFileScope
    ], // Specifica i permessi per Google Drive
  );
  double glucoseConcentration = 20; // Valore iniziale di concentrazione

  // Funzione per il sign-in a Google Drive
  Future<void> signInToGoogleDrive() async {
    try {
      _googleUser = await _googleSignIn.signIn();
      if (_googleUser != null) {
        _googleAuth = await _googleUser!.authentication;

        // Mostra un toast di conferma se il login ha avuto successo
        Fluttertoast.showToast(
          msg: "Successfully signed in to Google Drive!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        // L'utente ha annullato il login, mostra un toast di errore
        Fluttertoast.showToast(
          msg: "Sign-in cancelled.",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (error) {
      // In caso di errore, mostra un toast di errore
      Fluttertoast.showToast(
        msg: "Sign-in failed: $error",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      print('Sign-in failed: $error');
    }
  }

  void _insertExperimentInfo(DatabaseRepository dbr, int experimentId,
      List<FlSpot> smoothedDataPoints) {
    if (smoothedDataPoints.isNotEmpty) {
      try {
        // Estrai i valori OGTT e i tempi dai dati smoothed
        List<double> ogttCurve =
            smoothedDataPoints.map((point) => point.y).toList();
        List<double> timeCurve =
            smoothedDataPoints.map((point) => point.x).toList();

        // print("ogttcurveDouble nel DB $ogttCurve");
        // print("timecurveDouble  nel DB $timeCurve");

        // Converti le liste in stringhe per salvarle nel database
        String ogttCurveStr = ExperimentInfo.convertListToString(ogttCurve);
        String timeCurveStr = ExperimentInfo.convertListToString(timeCurve);

        // print("ogttcurveStringa nel DB $ogttCurveStr");
        // print("timecurveStringa  nel DB $timeCurveStr");

        // Crea un oggetto ExperimentInfo con i dati smoothed
        ExperimentInfo experimentInfo = ExperimentInfo(
            experimentId,
            widget.pzId,
            widget.pzgender,
            0,
            DateTime.now().add(Duration(minutes: 10)),
            false,
            widget.pzage,
            widget.pzweight,
            widget.pzheight,
            widget.typeofclamp,
            widget.pzgroup,
            ogttCurveStr, // Memorizza la curva OGTT smoothed come stringa
            timeCurveStr,
            glucoseConcentration // Memorizza i tempi smoothed come stringa
            );

        // Inserisci i dati nel database
        dbr.insertExperimentInfo(experimentInfo);
      } catch (e) {
        print('Error processing the smoothed data: $e');
      }
    } else {
      // Inserisci i dati di default se i dati smoothed non sono disponibili
      ExperimentInfo experimentInfo = ExperimentInfo(
          experimentId,
          widget.pzId,
          widget.pzgender,
          0,
          DateTime.now().add(Duration(minutes: 10)),
          false,
          widget.pzage,
          widget.pzweight,
          widget.pzheight,
          widget.typeofclamp,
          widget.pzgroup,
          '', // Nessun dato OGTT smoothed
          '',
          glucoseConcentration // Nessun dato sui tempi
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

  static List<double> convertStringToList(String str) {
    return str.split(',').map((e) => double.parse(e)).toList();
  }

  static String convertListToString(List<double> list) {
    return list.join(',');
  }

  Future<void> _proceedToNextScreen(DatabaseRepository dbr, int id,
      String time_curve, String ogtt_curve) async {
    id++;
    print("time_curve: $time_curve");
    print("ogtt_curve: $ogtt_curve");
    List<double> time_list = convertStringToList(time_curve);
    List<double> ogtt_list = convertStringToList(ogtt_curve);

    // Verifica se la concentrazione di glucosio è -100
    if (glucoseConcentration == -100) {
      // Mostra un toast di errore
      Fluttertoast.showToast(
        msg: "Select a valid concentration of glucose for the infusion.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return; // Interrompi la funzione, non proseguire
    }

    if (ogtt_list.length < 311) {
      double lastValue = ogtt_list.last;
      for (int i = ogtt_list.length; i < 311; i++) {
        ogtt_list.add(
            lastValue); // Aggiungi l'ultimo valore ripetuto fino a 300 campioni
      }
    }

    // Allunga la curva dei tempi fino a 300 campioni
    if (time_list.length < 312) {
      double lastTime = time_list.last;
      int initialLength = time_list.length;
      for (int i = initialLength; i < 312; i++) {
        time_list.add(lastTime +
            (i -
                initialLength +
                1)); // Aggiungi nuovi tempi lineari correttamente
      }
    }

    List<FlSpot> smoothedDataPoints_adjusted =
        convertToFlSpots(Vector.fromList(ogtt_list), time_list);

    print(
        "length of smoothedDataPoints_adjusted: ${smoothedDataPoints_adjusted.length}");

    print(
        "last value of smoothedDataPoints_adjusted: ${smoothedDataPoints_adjusted.last}");

    _insertExperimentInfo(dbr, id, smoothedDataPoints_adjusted);

    Provider.of<Preferences>(context, listen: false).setIsFirstRun(true);
    Provider.of<Preferences>(context, listen: false).saveIsExperiment(true);
    Provider.of<Preferences>(context, listen: false).saveIdExperiment(id);
    Provider.of<Preferences>(context, listen: false).setSuggestionOn(false);

    Navigator.of(context).pop(); // Chiudi il dialogo di caricamento

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => Experiment(),
      ),
    );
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

    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //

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
                List<double> ogtt_list = convertStringToList(widget.ogtt_curve);
                List<double> time_list = convertStringToList(widget.time_curve);
                List<FlSpot> dataPoints =
                    convertToFlSpots(Vector.fromList(ogtt_list), time_list);
                return SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                          child: Text(
                              isEnglish
                                  ? LandingStringsEn.thisIsOgtt
                                  : isItalian
                                      ? LandingStringsIt.thisIsOgtt
                                      : LandingStringsDe.thisIsOgtt,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize:
                                      GluclasAppThemeData.mediumFontSize))),
                      Padding(
                        padding: EdgeInsets.all(screenHeight / 784 * 16.0),
                        child: SizedBox(
                          height:
                              screenHeight / 784 * 300, // Altezza del grafico
                          child: BgChartISODialog(
                              dataPoints: dataPoints,
                              controller: zoomController),
                        ),
                      ),
                      SizedBox(height: screenHeight / 784 * 1),
                      // Bottone per selezionare la concentrazione di glucosio
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: _showGlucoseConcentrationDialog,
                            child: Text('Modify glucose concentration'),
                          ),
                          if (glucoseConcentration != -100)
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                '${glucoseConcentration!.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: GluclasAppThemeData.mediumFontSize,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: screenHeight / 784 * 20),
                      Center(
                        child: Text(
                          isEnglish
                              ? LandingStringsEn.whenReady
                              : isItalian
                                  ? LandingStringsIt.whenReady
                                  : LandingStringsDe.whenReady,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: GluclasAppThemeData.bigFontSize),
                        ),
                      ),
                      // SizedBox(height: screenHeight / 784 * 20),
                      // ElevatedButton(
                      //   onPressed: signInToGoogleDrive,
                      //   child: Text('Sign in to Google Drive'),
                      // ),

                      SizedBox(height: screenHeight / 784 * 20),
                      Center(
                        child: OutlinedButton(
                          onPressed: () {
                            _proceedToNextScreen(
                                dbr, id, widget.time_curve, widget.ogtt_curve);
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
                  ),
                );
              } else {
                List<double> ogtt_list = convertStringToList(widget.ogtt_curve);
                List<double> time_list = convertStringToList(widget.time_curve);
                List<FlSpot> dataPoints =
                    convertToFlSpots(Vector.fromList(ogtt_list), time_list);
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                        child: Text(
                            isEnglish
                                ? LandingStringsEn.thisIsOgtt
                                : isItalian
                                    ? LandingStringsIt.thisIsOgtt
                                    : LandingStringsDe.thisIsOgtt,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: GluclasAppThemeData.mediumFontSize))),
                    Padding(
                      padding: EdgeInsets.all(screenHeight / 784 * 16.0),
                      child: SizedBox(
                        height: screenHeight / 784 * 300, // Altezza del grafico
                        child: BgChartISODialog(
                            dataPoints: dataPoints, controller: zoomController),
                      ),
                    ),
                    SizedBox(height: screenHeight / 784 * 1),
                    // Bottone per selezionare la concentrazione di glucosio
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: _showGlucoseConcentrationDialog,
                          child: Text('Modify glucose concentration'),
                        ),
                        if (glucoseConcentration != -100)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(
                              '${glucoseConcentration!.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: GluclasAppThemeData.mediumFontSize,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: screenHeight / 784 * 20),
                    Center(
                      child: Text(
                        isEnglish
                            ? LandingStringsEn.whenReady
                            : isItalian
                                ? LandingStringsIt.whenReady
                                : LandingStringsDe.whenReady,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: GluclasAppThemeData.bigFontSize),
                      ),
                    ),

                    SizedBox(height: screenHeight / 784 * 20),
                    Center(
                      child: OutlinedButton(
                        onPressed: () {
                          _csvData = [];
                          _proceedToNextScreen(dbr, counterID,
                              widget.time_curve, widget.ogtt_curve);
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

  // Funzione per aprire il dialogo per la selezione della concentrazione
  void _showGlucoseConcentrationDialog() {
    double tempGlucoseConcentration = glucoseConcentration == -100
        ? 20
        : glucoseConcentration; // Se non è stato scelto, parte da 20

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Select the glucose concentration"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Concentration (%): ${tempGlucoseConcentration.toStringAsFixed(1)}%",
                  ),
                  Slider(
                    value: tempGlucoseConcentration,
                    min: 0,
                    max: 50, // Range da 0 a 50
                    divisions: 10, // Step di 5 (50 / 5 = 10)
                    label: "${tempGlucoseConcentration.toStringAsFixed(1)}%",
                    onChanged: (double newValue) {
                      setDialogState(() {
                        tempGlucoseConcentration = newValue;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: Text("Cancel"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text("Confirm"),
                  onPressed: () {
                    setState(() {
                      glucoseConcentration =
                          tempGlucoseConcentration; // Aggiorna il valore nella pagina principale
                    });
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
