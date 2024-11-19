// ignore_for_file: non_constant_identifier_names

import 'dart:async';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/auth_provider.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/main.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_eu.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_chart.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_eu.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:gluclas_app/widget/confirmation_dialogs.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:googleapis/drive/v2.dart' as drive_v2;
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_iso-iv_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:gluclas_app/models/entities/note.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

// This page shows the choesen experiment stopped, it doesn't have the timer and it doesn't permit to insert new blood glucose values of glucose infusion rates

class ExperimentStopped extends StatefulWidget {
  const ExperimentStopped({super.key});
  static const routename = 'ExperimentStopped';

  @override
  State<ExperimentStopped> createState() => _ExperimentStopped();
}

class _ExperimentStopped extends State<ExperimentStopped> {
  _ExperimentStopped();
  late ZoomableController zoomController;

  List<FlSpot> dataPoints = [];
  List<FlSpot> dataPointsActual = [];
  List<FlSpot> dataPointsSuggested = [];
  late DatabaseRepository repository;

  var heart = false;
  dynamic selected;
  bool isCounting = false;
  int counter = 1;
  DateTime time_measurement = DateTime.now();
  DateTime time_dose = DateTime.now();

  bool measurementInserted = false;
  bool doseInserted = false;
  //final int duration_global = 30; //nel mio caso 24h
  final int duration_measurmentDialog = 15;
  final int duration_doseDialog = 10;
  bool scelgoio = false;

  Preferences? prefs;
  DriveAuthProvider? driveAuthProvider;
  double? _minTimeValue;

  @override
  void initState() {
    super.initState();
    zoomController = ZoomableController(minTimeValue: 0.0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // <- default icon name is @mipmap/ic_launcher
      driveAuthProvider =
          Provider.of<DriveAuthProvider>(context, listen: false);
      driveAuthProvider!.loadAuthentication();
      repository = Provider.of<DatabaseRepository>(context, listen: false);
      _fetchMinTimeValue();
    });
  }

  void _fetchMinTimeValue() async {
    // Recupera la stringa dei tempi dal database
    String timestring = await fetchTimestringFromDatabase();

    // Converte la stringa in una lista di numeri
    List<double> timeValues = timestring
        .split(',')
        .map((value) => double.tryParse(value) ?? 0.0)
        .toList();

    // Calcola il valore minimo dalla lista
    double minValue = timeValues.reduce((a, b) => a < b ? a : b);

    // Aggiorna _minTimeValue e forza il rebuild dell'interfaccia
    setState(() {
      _minTimeValue = minValue;
      zoomController =
          ZoomableController(minTimeValue: _minTimeValue!.toDouble());
    });
  }

  Future<String> fetchTimestringFromDatabase() async {
    ExperimentInfo? exp =
        await repository.findOneExperiment(prefs!.getIdExperiment());
    return exp!.time_curve;
  }

  Future<DateTime?> fetchTstart(int idExp) async {
    ExperimentInfo? exp =
        await Provider.of<DatabaseRepository>(context, listen: false)
            .findOneExperiment(idExp);
    return exp?.tStart;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    prefs = Provider.of<Preferences>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //

    int idExp = prefs!.getIdExperiment();
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    return Scaffold(
        appBar: AppBar(
          backgroundColor: GluclasAppThemeData.primaryColor,
          centerTitle: true,
          title: Consumer<DatabaseRepository>(builder: (context, dbr, child) {
            return FutureBuilder<ExperimentInfo?>(
              future: dbr.findOneExperiment(idExp),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final data = snapshot.data;
                  return Text(data!.typeofclamp);
                } else {
                  return const CircularProgressIndicator();
                }
              },
            );
          }),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.backspace),
              tooltip: isEnglish
                  ? ExperimentStringsEn.back
                  : isItalian
                      ? ExperimentStringsIt.back
                      : ExperimentStringsDe.back,
              onPressed: () =>
                  ConfirmationDialogs.showConfirmationDialog(context),
            ),
          ],
        ),

        /// BODY ////
        body: Center(
          child: FractionallySizedBox(
            child: ListView(
              padding: EdgeInsets.all(screenHeight / 784 * 8),
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        Text(
                          isEnglish
                              ? ExperimentStringsEn.experimentStopped
                              : isItalian
                                  ? ExperimentStringsIt.experimentStopped
                                  : ExperimentStringsDe.experimentStopped,
                          style: TextStyle(
                              fontSize: 20,
                              color: GluclasAppThemeData.fourthColor),
                        ),
                      ],
                    ),
                  ],
                ),
                Divider(
                    height: screenHeight / 784 * 10,
                    color: GluclasAppThemeData.trasparentColor),

                // Blood glucose chart
                Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                  return FutureBuilder(
                      future: dbr.findOneExperiment(idExp),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          final data = snapshot.data;

                          String typeOfClamp = data!.typeofclamp;

                          if (typeOfClamp ==
                                  ExperimentStringsEn.hyperglycemic ||
                              typeOfClamp ==
                                  ExperimentStringsIt.hyperglycemic ||
                              typeOfClamp ==
                                  ExperimentStringsDe.hyperglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartHyper(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.euglycemic ||
                              typeOfClamp == ExperimentStringsIt.euglycemic ||
                              typeOfClamp == ExperimentStringsDe.euglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartEu(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.hypoglycemic ||
                              typeOfClamp == ExperimentStringsIt.hypoglycemic ||
                              typeOfClamp == ExperimentStringsDe.hypoglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartHypo(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp == ExperimentStringsEn.isoIV ||
                              typeOfClamp == ExperimentStringsIt.isoIV ||
                              typeOfClamp == ExperimentStringsDe.isoIV) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartISO(
                                dataPoints: dataPoints,
                                controller: zoomController,
                              ),
                            );
                          } else {
                            return const CircularProgressIndicator();
                          }
                        } else {
                          return const CircularProgressIndicator();
                        }
                      });
                }),

                Divider(
                    height: screenHeight / 784 * 20,
                    color: GluclasAppThemeData.trasparentColor),

                // GIR chart
                Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                  return FutureBuilder(
                      future: dbr.findOneExperiment(idExp),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          final data = snapshot.data;

                          String typeOfClamp = data!.typeofclamp;

                          if (typeOfClamp ==
                                  ExperimentStringsEn.hyperglycemic ||
                              typeOfClamp ==
                                  ExperimentStringsIt.hyperglycemic ||
                              typeOfClamp ==
                                  ExperimentStringsDe.hyperglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: GirChartHyper(
                                  dataPointsActual: dataPointsActual,
                                  dataPointsSuggested: dataPointsSuggested),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.euglycemic ||
                              typeOfClamp == ExperimentStringsIt.euglycemic ||
                              typeOfClamp == ExperimentStringsDe.euglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: GirChartEu(
                                  dataPointsActual: dataPoints,
                                  dataPointsSuggested: dataPointsSuggested),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.hypoglycemic ||
                              typeOfClamp == ExperimentStringsIt.hypoglycemic ||
                              typeOfClamp == ExperimentStringsDe.hypoglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.27,
                              color: GluclasAppThemeData.primaryColor,
                              child: GirChartHypo(
                                  dataPointsActual: dataPoints,
                                  dataPointsSuggested: dataPointsSuggested),
                            );
                          } else if (typeOfClamp == ExperimentStringsEn.isoIV ||
                              typeOfClamp == ExperimentStringsIt.isoIV ||
                              typeOfClamp == ExperimentStringsDe.isoIV) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.33,
                              color: GluclasAppThemeData.primaryColor,
                              child: GirChartISO(
                                dataPointsActual: dataPoints,
                                dataPointsSuggested: dataPointsSuggested,
                                controller: zoomController,
                              ),
                            );
                          } else {
                            return const CircularProgressIndicator();
                          }
                        } else {
                          return const CircularProgressIndicator();
                        }
                      });
                }),

                Divider(
                    height: screenHeight / 784 * 20, color: Colors.transparent),

                Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                  return FutureBuilder<DateTime?>(
                      future: fetchTstart(
                          idExp), // Ottieni l'inizio dell'esperimento
                      builder: (context, snapshotTstart) {
                        if (snapshotTstart.connectionState ==
                            ConnectionState.waiting) {
                          return CircularProgressIndicator(); // Mostra un indicatore di caricamento mentre attendi il risultato
                        }
                        if (snapshotTstart.hasError ||
                            !snapshotTstart.hasData) {
                          return Text('Errore o nessun dato disponibile');
                        }

                        // Se il dato esiste, prosegui con l'interfaccia
                        DateTime? tStart = snapshotTstart.data;

                        // tStart = DateTime(tStart!.year, tStart.month,
                        //     tStart.day, tStart.hour, tStart.minute);

                        return FutureBuilder(
                            future: dbr
                                .findLastExperimentDataByIdExpNotDeletedNotOld(
                                    idExp), // da cambiare provider in db per trovare ultimo dato sennò al restart non trova dati. HO TOLO LA RICHIESTA DI IDDATA TATNO SI PRENDE COMUNQUE L'ULTIMO DATO DELL'ESPERIMENTO SOLO CON L'IDEXP
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                final data = snapshot.data;

                                double LastMeasurementdb = data!.measurements;
                                String LastMeasurementdb_string =
                                    LastMeasurementdb == -66
                                        ? "N/A"
                                        : LastMeasurementdb.toStringAsFixed(2);
                                DateTime LastMeasurementTimedb =
                                    data.time_measurement;

                                int minutesFromStart_meas =
                                    LastMeasurementTimedb.difference(tStart!)
                                        .inMinutes;
                                String minuteFromStart_meas_string =
                                    minutesFromStart_meas.toString();

                                String hourandminutes_meas =
                                    "${LastMeasurementTimedb.hour}:${LastMeasurementTimedb.minute.toString().padLeft(2, '0')}";

                                double LastSuggestedDosedb =
                                    data.suggested_dose;
                                String LastSuggestedDosedb_string =
                                    LastSuggestedDosedb.toStringAsFixed(0);
                                double LastManualDosedb = data.manual_dose;
                                String LastManualDosedb_string =
                                    LastManualDosedb.toStringAsFixed(0);

                                print(
                                    "LastSuggestedDosedb_string: $LastSuggestedDosedb_string");
                                print(
                                    "LastManualDosedb_string: $LastManualDosedb_string");

                                DateTime LastDataTimedb = data.time_dose;
                                int minutesFromStart_dose =
                                    LastDataTimedb.difference(tStart).inMinutes;
                                String minuteFromStart_dose_string =
                                    minutesFromStart_dose.toString();

                                String hourandminutes_dose =
                                    "${LastDataTimedb.hour}:${LastDataTimedb.minute.toString().padLeft(2, '0')}";

                                bool selectedIsSuggested =
                                    data.selectedIsSuggested;

                                bool doseAlreadyInserted =
                                    data.isDoseAlreadyInserted;

                                return Container(
                                  color: GluclasAppThemeData.primaryColor,
                                  // height: MediaQuery.of(context).size.height * (0.05),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Expanded(
                                        child: Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                screenHeight / 784 * 10.0),
                                          ),
                                          elevation: 5,
                                          child: Padding(
                                            padding: EdgeInsets.all(
                                                screenHeight / 784 * 8.0),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Text(
                                                  isEnglish
                                                      ? ExperimentStringsEn
                                                          .lastBG
                                                      : isItalian
                                                          ? ExperimentStringsIt
                                                              .lastBG
                                                          : ExperimentStringsDe
                                                              .lastBG,
                                                  style: TextStyle(
                                                      fontSize:
                                                          GluclasAppThemeData
                                                              .smallerFontSize),
                                                ),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '$LastMeasurementdb_string   ',
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize:
                                                            GluclasAppThemeData
                                                                .smallerFontSize,
                                                      ),
                                                    ),
                                                    Text(
                                                      isEnglish
                                                          ? ExperimentStringsEn
                                                              .at
                                                          : isItalian
                                                              ? ExperimentStringsIt
                                                                  .at
                                                              : ExperimentStringsDe
                                                                  .at,
                                                      style: TextStyle(
                                                          fontSize:
                                                              GluclasAppThemeData
                                                                  .smallerFontSize),
                                                    ),
                                                    Text(
                                                      ('$minuteFromStart_meas_string min ($hourandminutes_meas)'),
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize:
                                                            GluclasAppThemeData
                                                                .smallerFontSize,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                screenHeight / 784 * 10.0),
                                          ),
                                          elevation: 5,
                                          child: Padding(
                                            padding: EdgeInsets.all(
                                                screenHeight / 784 * 8.0),
                                            child: doseAlreadyInserted
                                                ? Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      Text(
                                                        isEnglish
                                                            ? ExperimentStringsEn
                                                                .lastGIR
                                                            : isItalian
                                                                ? ExperimentStringsIt
                                                                    .lastGIR
                                                                : ExperimentStringsDe
                                                                    .lastGIR,
                                                        style: TextStyle(
                                                            fontSize:
                                                                GluclasAppThemeData
                                                                    .smallerFontSize),
                                                      ),
                                                      Row(
                                                        children: [
                                                          Text(
                                                            '$LastManualDosedb_string  ',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    GluclasAppThemeData
                                                                        .smallerFontSize),
                                                          ),
                                                          Text(
                                                            doseAlreadyInserted
                                                                ? isEnglish
                                                                    ? ExperimentStringsEn
                                                                        .at
                                                                    : isItalian
                                                                        ? ExperimentStringsIt
                                                                            .at
                                                                        : ExperimentStringsDe
                                                                            .at
                                                                : '',
                                                            style: TextStyle(
                                                                fontSize:
                                                                    GluclasAppThemeData
                                                                        .smallerFontSize),
                                                          ),
                                                          Text(
                                                            ('$minuteFromStart_dose_string min ($hourandminutes_dose)'),
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize:
                                                                  GluclasAppThemeData
                                                                      .smallerFontSize,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  )
                                                : Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      Text(
                                                        isEnglish
                                                            ? ExperimentStringsEn
                                                                .noGIR
                                                            : isItalian
                                                                ? ExperimentStringsIt
                                                                    .noGIR
                                                                : ExperimentStringsDe
                                                                    .noGIR,
                                                        style: TextStyle(
                                                            fontSize:
                                                                GluclasAppThemeData
                                                                    .smallerFontSize),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                return SingleChildScrollView(
                                    child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                        child: Card(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      screenHeight / 784 * 10),
                                            ),
                                            elevation: 5,
                                            child: Padding(
                                                padding: EdgeInsets.all(
                                                    screenHeight / 784 * 8.0),
                                                child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      Text(
                                                        isEnglish
                                                            ? ExperimentStringsEn
                                                                .noBG
                                                            : isItalian
                                                                ? ExperimentStringsIt
                                                                    .noBG
                                                                : ExperimentStringsDe
                                                                    .noBG,
                                                        style: TextStyle(
                                                            fontSize:
                                                                GluclasAppThemeData
                                                                    .smallerFontSize),
                                                      ),
                                                    ])))),
                                    Expanded(
                                        child: Card(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      screenHeight /
                                                          784 *
                                                          10.0),
                                            ),
                                            elevation: 5,
                                            child: Padding(
                                              padding: EdgeInsets.all(
                                                  screenHeight / 784 * 8.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  Text(
                                                    isEnglish
                                                        ? ExperimentStringsEn
                                                            .noGIR
                                                        : isItalian
                                                            ? ExperimentStringsIt
                                                                .noGIR
                                                            : ExperimentStringsDe
                                                                .noGIR,
                                                    style: TextStyle(
                                                        fontSize:
                                                            GluclasAppThemeData
                                                                .smallerFontSize),
                                                  ),
                                                ],
                                              ),
                                            )))
                                  ],
                                ));
                              }
                            });
                      });
                })
              ],
            ),
          ),
        ),
        drawer: Drawer(
          backgroundColor: GluclasAppThemeData.primaryColor,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                int idExp = prefs!.getIdExperiment();
                return FutureBuilder(
                    future: dbr.findOneExperiment(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;
                        String pzId = data!.pzId;
                        String pzgender = data.pzgender;
                        int pzage = data.pzage;
                        double pzweight = data.pzweight;
                        double pzheight = data.pzheight;
                        String pzgroup = data.pzgroup;
                        double glucose_concentration =
                            data.glucose_concentration;
                        return Column(
                          children: [
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.experimentNumberWithID(
                                      idExp)
                                  : isItalian
                                      ? ExperimentStringsIt
                                          .experimentNumberWithID(idExp)
                                      : ExperimentStringsDe
                                          .experimentNumberWithID(idExp)),
                            ),
                            const SizedBox(height: 10),
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.patientID
                                  : isItalian
                                      ? ExperimentStringsIt.patientID
                                      : ExperimentStringsDe.patientID),
                              subtitle: Text(pzId),
                            ),
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.patientGroup
                                  : isItalian
                                      ? ExperimentStringsIt.patientGroup
                                      : ExperimentStringsDe.patientGroup),
                              subtitle: Text(pzgroup),
                            ),
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.gender
                                  : isItalian
                                      ? ExperimentStringsIt.gender
                                      : ExperimentStringsDe.gender),
                              subtitle: Text(pzgender),
                            ),
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.age
                                  : isItalian
                                      ? ExperimentStringsIt.age
                                      : ExperimentStringsDe.age),
                              subtitle: Text(pzage == -1
                                  ? isEnglish
                                      ? ExperimentStringsEn.notInserted
                                      : isItalian
                                          ? ExperimentStringsIt.notInserted
                                          : ExperimentStringsDe.notInserted
                                  : isEnglish
                                      ? ExperimentStringsEn.pzAgewithAge(pzage)
                                      : isItalian
                                          ? ExperimentStringsIt.pzAgewithAge(
                                              pzage)
                                          : ExperimentStringsDe.pzAgewithAge(
                                              pzage)),
                            ),
                            ListTile(
                              title: Text(isEnglish
                                  ? ExperimentStringsEn.height
                                  : isItalian
                                      ? ExperimentStringsIt.height
                                      : ExperimentStringsDe.height),
                              subtitle: Text(pzheight == -1
                                  ? isEnglish
                                      ? ExperimentStringsEn.notInserted
                                      : isItalian
                                          ? ExperimentStringsIt.notInserted
                                          : ExperimentStringsDe.notInserted
                                  : isEnglish
                                      ? ExperimentStringsEn.pzHeightwithHeight(
                                          pzheight)
                                      : isItalian
                                          ? ExperimentStringsIt
                                              .pzHeightwithHeight(pzheight)
                                          : ExperimentStringsDe
                                              .pzWeightwithWeight(pzweight)),
                            ),
                            ListTile(
                                title: Text(isEnglish
                                    ? ExperimentStringsEn.weight
                                    : isItalian
                                        ? ExperimentStringsIt.weight
                                        : ExperimentStringsDe.weight),
                                subtitle: Text(pzweight == -1
                                    ? isEnglish
                                        ? ExperimentStringsEn.notInserted
                                        : isItalian
                                            ? ExperimentStringsIt.notInserted
                                            : ExperimentStringsDe.notInserted
                                    : isEnglish
                                        ? ExperimentStringsEn
                                            .pzWeightwithWeight(pzweight)
                                        : isItalian
                                            ? ExperimentStringsIt
                                                .pzWeightwithWeight(pzweight)
                                            : ExperimentStringsDe
                                                .pzWeightwithWeight(pzweight))),
                            ListTile(
                                title: Text("Glucose concentration (%)"),
                                subtitle:
                                    Text(glucose_concentration.toString())),
                            ElevatedButton(
                              onPressed: () {
                                _showExperimentDataDialog(context, idExp);
                              },
                              child: Text(isEnglish
                                  ? ExperimentStringsEn.seeExpData
                                  : isItalian
                                      ? ExperimentStringsIt.seeExpData
                                      : ExperimentStringsDe.seeExpData),
                            ),
                            SizedBox(height: screenHeight / 784 * 10),
                            ElevatedButton(
                              onPressed: () {
                                _showNotes(context, idExp);
                              },
                              child: Text("See General Notes"),
                            ),
                          ],
                        );
                      } else {
                        return const CircularProgressIndicator();
                      }
                    });
              })
            ],
          ),
        ));
  }

  Widget _buildErrorMessage(bool isEnglish, bool isItalian, bool isGerman) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    return SizedBox(
      width: screenHeight / 784 * 200.0,
      height: screenHeight / 784 * 100.0,
      child: Center(
        child: Text(
          isEnglish
              ? ExperimentStringsEn.loadingError
              : isItalian
                  ? ExperimentStringsIt.loadingError
                  : ExperimentStringsDe.loadingError,
        ),
      ),
    );
  }

  Widget _buildNoDataMessage(bool isEnglish, bool isItalian, bool isGerman) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    return SizedBox(
      width: screenHeight / 784 * 200.0,
      height: screenHeight / 784 * 100.0,
      child: Center(
        child: Text(
          isEnglish
              ? ExperimentStringsEn.noData
              : isItalian
                  ? ExperimentStringsIt.noData
                  : ExperimentStringsDe.noData,
        ),
      ),
    );
  }

  void _showExperimentDataDialog(BuildContext context, int idExperiment) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    final driveAuthProvider =
        Provider.of<DriveAuthProvider>(context, listen: false);
    final driveApi = driveAuthProvider.driveApi;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isEnglish
                ? ExperimentStringsEn.experimentData
                : isItalian
                    ? ExperimentStringsIt.experimentData
                    : ExperimentStringsDe.experimentData,
          ),
          content: Consumer<DatabaseRepository>(
            builder: (context, dbr, child) {
              return FutureBuilder<List<ExperimentData>>(
                future: _fetchExperimentDataNotDeleted(dbr, idExperiment),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return _buildErrorMessage(isEnglish, isItalian, isGerman);
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildNoDataMessage(isEnglish, isItalian, isGerman);
                  }

                  // Fetch ExperimentInfo
                  return FutureBuilder<ExperimentInfo?>(
                    future: _fetchExperimentInfo(dbr, idExperiment),
                    builder: (context, infoSnapshot) {
                      if (infoSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (infoSnapshot.hasError) {
                        return _buildErrorMessage(
                            isEnglish, isItalian, isGerman);
                      } else if (!infoSnapshot.hasData) {
                        return _buildNoDataMessage(
                            isEnglish, isItalian, isGerman);
                      }

                      final experimentInfo = infoSnapshot.data!;

                      // Fetch Notes
                      return FutureBuilder<List<Note>>(
                        future: _fetchNotes(dbr, idExperiment),
                        builder: (context, notesSnapshot) {
                          if (notesSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (notesSnapshot.hasError) {
                            return _buildErrorMessage(
                                isEnglish, isItalian, isGerman);
                          }

                          final notes = notesSnapshot.data!;

                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: 200.0,
                              maxWidth: MediaQuery.of(context).size.width * 0.9,
                              minHeight: 100.0,
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.5,
                            ),
                            child: SingleChildScrollView(
                              child: Wrap(
                                children: [
                                  _buildDataTable(
                                      snapshot.data!, experimentInfo),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                isEnglish
                    ? ExperimentStringsEn.exportData
                    : isItalian
                        ? ExperimentStringsIt.exportData
                        : ExperimentStringsDe.exportData,
              ),
              onPressed: () {
                // Chiudi il dialogo e avvia l'esportazione dei dati
                Navigator.of(context).pop();
                // Passa i dati ottenuti per l'esportazione
                _fetchExperimentData(
                        Provider.of<DatabaseRepository>(context, listen: false),
                        idExperiment)
                    .then((data) {
                  return _fetchExperimentInfo(
                          Provider.of<DatabaseRepository>(context,
                              listen: false),
                          idExperiment)
                      .then((info) {
                    if (info != null) {
                      _fetchNotes(
                              Provider.of<DatabaseRepository>(context,
                                  listen: false),
                              idExperiment)
                          .then((notes) async {
                        List<File> files =
                            await _exportDataToCSVFinalAndCompleteDatabase(
                                info, data, notes, context);
                        Fluttertoast.showToast(
                          msg: "Files exported successfully.",
                          toastLength: Toast.LENGTH_LONG,
                          backgroundColor: Colors.green,
                          textColor: Colors.white,
                        );
                        if (driveAuthProvider.isAuthenticated) {
                          try {
                            await _uploadFilesToDrive(
                                driveAuthProvider.driveApi!,
                                files[0],
                                files[1]);
                            Fluttertoast.showToast(
                              msg:
                                  "Files uploaded successfully to Google Drive.",
                              toastLength: Toast.LENGTH_LONG,
                              backgroundColor: Colors.green,
                              textColor: Colors.white,
                            );
                          } catch (e) {
                            Fluttertoast.showToast(
                              msg: "Failed to upload files to Google Drive: $e",
                              toastLength: Toast.LENGTH_LONG,
                              backgroundColor: Colors.red,
                              textColor: Colors.white,
                            );
                          }
                        }
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Experiment Info not found')),
                      );
                    }
                  });
                });
              },
            ),
            TextButton(
              child: Text(
                isEnglish
                    ? ExperimentStringsEn.close
                    : isItalian
                        ? ExperimentStringsIt.close
                        : ExperimentStringsDe.close,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<List<File>> _exportDataToCSVFinalAndCompleteDatabase(
      ExperimentInfo info,
      List<ExperimentData> data,
      List<Note> allNotes,
      BuildContext context) async {
    if (!mounted || prefs == null) return [];

    // Richiedi i permessi prima di procedere

    if (!await Permission.manageExternalStorage.isGranted) {
      Fluttertoast.showToast(
        msg: "Storage permission denied. Cannot save files.",
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return []; // Esci se il permesso non è stato concesso
    }

    int idExp = prefs!.getIdExperiment();
    DateTime tStart = info.tStart;

    // Filtra per ottenere solo l'ultima versione di ciascun dato non eliminato
    Map<int, ExperimentData> latestDataMap = {};
    for (var expData in data) {
      if (!expData.isDeleted) {
        if (latestDataMap.containsKey(expData.ID)) {
          if (expData.version > latestDataMap[expData.ID]!.version) {
            latestDataMap[expData.ID] = expData;
          }
        } else {
          latestDataMap[expData.ID] = expData;
        }
      }
    }

    List<ExperimentData> filteredData = latestDataMap.values.toList();

    // Separa le note in generali e linkate ai dati
    List<Note> generalNotes =
        allNotes.where((note) => !note.isLinkedToData).toList();
    Map<int, Note> linkedNotesMap = {
      for (var note in allNotes
          .where((note) => note.isLinkedToData && note.dataId != null))
        note.dataId!: note
    };

    print("questo è l'ultimo sumerror: ${filteredData.last.sum_error}");

    // Funzione per convertire i dati finali in formato CSV
    List<List<dynamic>> prepareCsvDataFinal(
        List<ExperimentData> dataset, List<Note> notes) {
      List<double> ogttValues = info.ogtt_curve
          .split(',')
          .where((value) => double.tryParse(value) != null)
          .map((value) => double.parse(value))
          .toList();

      return [
        [
          'Type',
          'Time from start [min]',
          'BG time',
          'OGTT BG value [mmol/l]',
          'BG [mmol/l]',
          'GIR time',
          'GIR actual [ml/h]',
          'GIR suggested [ml/h]',
          'Note'
        ],
        ...dataset.map((row) {
          int minutesFromStartBG =
              row.time_measurement.difference(tStart).inMinutes;
          String? linkedNoteText = linkedNotesMap[row.ID]?.noteText;

          return [
            'Data',
            minutesFromStartBG,
            row.measurements == -66
                ? "Not Available"
                : row.measurements == -88
                    ? "Not inserted"
                    : "${row.time_measurement.hour}:${row.time_measurement.minute.toString().padLeft(2, '0')}",
            minutesFromStartBG - _minTimeValue! < ogttValues.length
                ? ogttValues[minutesFromStartBG - _minTimeValue!.toInt()]
                    .toStringAsFixed(2)
                : "N/A",
            row.measurements == -66
                ? "Not Available"
                : row.measurements == -88
                    ? "Not inserted"
                    : row.measurements,
            row.manual_dose == -77
                ? "Not Inserted"
                : row.manual_dose == -88
                    ? "Not Inserted"
                    : "${row.time_dose.hour}:${row.time_dose.minute.toString().padLeft(2, '0')}",
            row.manual_dose == -77
                ? "Not Inserted"
                : row.manual_dose == -88
                    ? "Not Inserted"
                    : row.manual_dose.toStringAsFixed(0),
            row.suggested_dose == -77
                ? "Suggestion OFF"
                : row.suggested_dose == -88
                    ? "Not Inserted"
                    : row.suggested_dose.toStringAsFixed(0),
            linkedNoteText ?? '',
          ];
        }),
        ...generalNotes.map((note) {
          int minutesFromStart = note.noteTime.difference(tStart).inMinutes;
          return [
            'General Note',
            minutesFromStart,
            '',
            '',
            '',
            '',
            '',
            '',
            note.noteText,
          ];
        })
      ];
    }

    // Funzione per convertire tutto il database in formato CSV
    List<List<dynamic>> prepareCsvDataCompleteDatabase(
        ExperimentInfo info, List<ExperimentData> data, List<Note> notes) {
      return [
        ['Table', 'Field', 'Value'],
        ['ExperimentInfo', 'ID', info.ID],
        ['ExperimentInfo', 'pzId', info.pzId],
        ['ExperimentInfo', 'pzgender', info.pzgender],
        ['ExperimentInfo', 'ticGlobal', info.ticGlobal],
        ['ExperimentInfo', 'tStart', info.tStart.toIso8601String()],
        ['ExperimentInfo', 'stopped', info.stopped],
        ['ExperimentInfo', 'pzage', info.pzage],
        ['ExperimentInfo', 'pzweight', info.pzweight],
        ['ExperimentInfo', 'pzheight', info.pzheight],
        ['ExperimentInfo', 'typeofclamp', info.typeofclamp],
        ['ExperimentInfo', 'pzgroup', info.pzgroup],
        ['ExperimentInfo', 'ogtt_curve', info.ogtt_curve],
        ['ExperimentInfo', 'time_curve', info.time_curve],
        ['ExperimentInfo', 'glucose_concentration', info.glucose_concentration],
        ...data.expand((row) => [
              ['ExperimentData', 'ID', row.ID],
              ['ExperimentData', 'measurements', row.measurements],
              [
                'ExperimentData',
                'time_measurement',
                row.time_measurement.toIso8601String()
              ],
              ['ExperimentData', 'IDExperiment', row.IDExperiment],
              ['ExperimentData', 'time_tic', row.time_tic],
              ['ExperimentData', 'suggested_dose', row.suggested_dose],
              ['ExperimentData', 'manual_dose', row.manual_dose],
              [
                'ExperimentData',
                'selectedIsSuggested',
                row.selectedIsSuggested
              ],
              ['ExperimentData', 'time_dose', row.time_dose.toIso8601String()],
              ['ExperimentData', 'sum_error', row.sum_error.toStringAsFixed(1)],
              [
                'ExperimentData',
                'isDoseAlreadyInserted',
                row.isDoseAlreadyInserted
              ],
              ['ExperimentData', 'isModifiedBG', row.isModifiedBG],
              ['ExperimentData', 'isModifiedGIR', row.isModifiedGIR],
              [
                'ExperimentData',
                'modificationTime',
                row.modificationTime.toIso8601String()
              ],
              [
                'ExperimentData',
                'deletionTime',
                row.deletionTime.toIso8601String()
              ],
              ['ExperimentData', 'version', row.version],
              ['ExperimentData', 'isBGinserted', row.isBGinserted],
              ['ExperimentData', 'isDeleted', row.isDeleted],
              ['ExperimentData', 'isBGold', row.isBGold],
              ['ExperimentData', 'isGIRold', row.isGIRold],
            ]),
        ...notes.expand((note) => [
              ['Notes', 'noteId', note.noteId],
              ['Notes', 'noteText', note.noteText],
              ['Notes', 'noteTime', note.noteTime.toIso8601String()],
              ['Notes', 'IDExperiment', note.IDExperiment],
              ['Notes', 'dataId', note.dataId],
              ['Notes', 'version', note.version],
              ['Notes', 'isLinkedToData', note.isLinkedToData]
            ])
      ];
    }

    String csvStringFinal = const ListToCsvConverter(fieldDelimiter: ';')
        .convert(prepareCsvDataFinal(filteredData, generalNotes));
    String csvStringCompleteDatabase =
        const ListToCsvConverter(fieldDelimiter: ';')
            .convert(prepareCsvDataCompleteDatabase(info, data, allNotes));

    // Salvataggio dei file
    Directory? directory;
    if (Platform.isAndroid) {
      directory =
          Directory('/storage/emulated/0/Download/ExperimentDataGluclas');
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (!(await directory.exists())) {
      await directory.create(recursive: true);
    }

    final filePathFinal = '${directory.path}/ExperimentData${idExp}Final.csv';
    File fileFinal = File(filePathFinal);
    await fileFinal.writeAsString(csvStringFinal);

    final filePathCompleteDatabase =
        '${directory.path}/CompleteDatabase${idExp}.csv';
    File fileCompleteDatabase = File(filePathCompleteDatabase);
    await fileCompleteDatabase.writeAsString(csvStringCompleteDatabase);

    return [fileFinal, fileCompleteDatabase];
  }

  // Funzione per caricare i file su Google Drive
  Future<void> _uploadFilesToDrive(drive.DriveApi driveApi, File fileFinal,
      File fileCompleteDatabase) async {
    // Specifica l'ID della cartella di Google Drive
    const folderId = '1e5jlLgWM7VO1t7l6pXVLKJlAvWByypPE';

    // Carica entrambi i file
    await uploadFileToDrive(driveApi, fileFinal, folderId);
    await uploadFileToDrive(driveApi, fileCompleteDatabase, folderId);
  }

// Funzione per caricare un singolo file su Google Drive
  Future<void> uploadFileToDrive(
      drive.DriveApi driveApi, File file, String folderId) async {
    final fileName = file.path.split('/').last;
    final existingFiles = await driveApi.files.list(
      q: "'$folderId' in parents and name = '$fileName' and trashed = false",
      spaces: 'drive',
    );

    // Elimina i file esistenti con lo stesso nome
    if (existingFiles.files != null && existingFiles.files!.isNotEmpty) {
      for (var existingFile in existingFiles.files!) {
        await driveApi.files.delete(existingFile.id!);
      }
    }

    // Crea il nuovo file
    final driveFile = drive.File();
    driveFile.name = fileName;
    driveFile.parents = [folderId];
    await driveApi.files.create(
      driveFile,
      uploadMedia: drive.Media(file.openRead(), file.lengthSync()),
    );
  }

  Future<List<ExperimentData>> _fetchExperimentData(
      DatabaseRepository dbr, int idExperiment) async {
    return await dbr.findExperimentData(idExperiment);
  }

  Future<List<Note>> _fetchNotes(
      DatabaseRepository dbr, int idExperiment) async {
    return await dbr.findNotesByExperiment(idExperiment);
  }

  Future<List<ExperimentData>> _fetchExperimentDataNotDeleted(
      DatabaseRepository dbr, int idExperiment) async {
    return await dbr.findExperimentDataNotDeleted(idExperiment);
  }

  Future<ExperimentInfo?> _fetchExperimentInfo(
      DatabaseRepository dbr, int idExperiment) async {
    return await dbr.findOneExperiment(idExperiment);
  }

  Widget _buildDataTable(
      List<ExperimentData> data, ExperimentInfo experimentInfo) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';

    final screenHeight = MediaQuery.of(context).size.height;
    DateTime tStart = experimentInfo.tStart;
    List<double> ogttValues = experimentInfo.ogtt_curve
        .split(',')
        .where((value) => double.tryParse(value) != null)
        .map((value) => double.parse(value))
        .toList();

    Map<int, ExperimentData> latestDataMap = {};
    for (var expData in data) {
      if (latestDataMap.containsKey(expData.ID)) {
        if (expData.version > latestDataMap[expData.ID]!.version) {
          latestDataMap[expData.ID] = expData;
        }
      } else {
        latestDataMap[expData.ID] = expData;
      }
    }

    List<ExperimentData> filteredData = latestDataMap.values.toList();
    filteredData
        .sort((a, b) => a.time_measurement.compareTo(b.time_measurement));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: screenHeight / 784 * 20.0,
        columns: [
          DataColumn(
            label: Text(
              isEnglish
                  ? ExperimentStringsEn.BGtime
                  : isItalian
                      ? ExperimentStringsIt.BGtime
                      : ExperimentStringsDe.BGtime,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          if (experimentInfo.typeofclamp == ExperimentStringsEn.isoIV)
            DataColumn(
              label: Text(
                isEnglish
                    ? ExperimentStringsEn.ogttValue
                    : isItalian
                        ? ExperimentStringsIt.ogttValue
                        : ExperimentStringsDe.ogttValue,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          DataColumn(
            label: Text(
              isEnglish
                  ? ExperimentStringsEn.BG
                  : isItalian
                      ? ExperimentStringsIt.BG
                      : ExperimentStringsDe.BG,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              isEnglish
                  ? ExperimentStringsEn.GIRtime
                  : isItalian
                      ? ExperimentStringsIt.GIRtime
                      : ExperimentStringsDe.GIRtime,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              isEnglish
                  ? ExperimentStringsEn.administeredGIRdata
                  : isItalian
                      ? ExperimentStringsIt.administeredGIRdata
                      : ExperimentStringsDe.administeredGIRdata,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              isEnglish
                  ? ExperimentStringsEn.suggestedGIRdata
                  : isItalian
                      ? ExperimentStringsIt.suggestedGIRdata
                      : ExperimentStringsDe.suggestedGIRdata,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text("Note", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
        rows: filteredData.map((experimentData) {
          int dataTic = experimentData.time_tic;
          bool isLastRow = experimentData == filteredData.last;

          int minutesFromStartBG =
              experimentData.time_measurement.difference(tStart).inMinutes;
          int minutesFromStartGIR =
              experimentData.time_dose.difference(tStart).inMinutes;

          return DataRow(
            cells: [
              DataCell(Text(
                experimentData.measurements == -66
                    ? "Not Available"
                    : experimentData.measurements == -88
                        ? "Not inserted"
                        : " $minutesFromStartBG (${experimentData.time_measurement.hour}:${experimentData.time_measurement.minute.toString().padLeft(2, '0')})",
                style: TextStyle(color: Colors.blueGrey),
              )),
              if (experimentInfo.typeofclamp == ExperimentStringsEn.isoIV)
                DataCell(Text(
                  minutesFromStartBG - _minTimeValue! < ogttValues.length
                      ? ogttValues[minutesFromStartBG - _minTimeValue!.toInt()]
                          .toStringAsFixed(2)
                      : "N/A",
                  style: TextStyle(color: Colors.blueGrey),
                )),
              DataCell(Text(
                experimentData.measurements == -66
                    ? "Not Available"
                    : experimentData.measurements == -88
                        ? "Not inserted"
                        : experimentData.measurements.toString(),
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(Text(
                experimentData.manual_dose == -77
                    ? "Not Inserted"
                    : experimentData.manual_dose == -88
                        ? "Not Inserted"
                        : "$minutesFromStartGIR (${experimentData.time_dose.hour}:${experimentData.time_dose.minute.toString().padLeft(2, '0')})",
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(
                Text(
                  experimentData.manual_dose == -77
                      ? "Not Inserted"
                      : experimentData.manual_dose == -88
                          ? "Not Inserted"
                          : experimentData.manual_dose.toStringAsFixed(0),
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
              DataCell(
                Text(
                  experimentData.suggested_dose == -77
                      ? "Suggestion OFF"
                      : experimentData.suggested_dose == -88
                          ? "Not Inserted"
                          : experimentData.suggested_dose.toStringAsFixed(0),
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
              DataCell(
                FutureBuilder<List<Note>>(
                  future: Provider.of<DatabaseRepository>(context,
                          listen: false)
                      .findNotesByData(experimentData.ID, experimentInfo.ID),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("Error");
                    } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      // Mostra la nota solo se collegata a questo dato
                      return IconButton(
                        icon: Icon(Icons.note, color: Colors.blue),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text("Note"),
                                content: Text(snapshot.data!.first.noteText),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Text("Close"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    } else {
                      return SizedBox.shrink(); // Nessuna nota presente
                    }
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showNotes(BuildContext context, int idExperiment) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("General Notes"),
          content: Consumer<DatabaseRepository>(
            builder: (context, databaseRepository, child) {
              return FutureBuilder<ExperimentInfo?>(
                future: databaseRepository.findOneExperiment(idExperiment),
                builder: (context, expSnapshot) {
                  if (expSnapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (expSnapshot.hasError || !expSnapshot.hasData) {
                    return Center(child: Text("Error loading experiment info"));
                  }

                  ExperimentInfo experimentInfo = expSnapshot.data!;
                  DateTime experimentStartTime = experimentInfo.tStart;

                  return FutureBuilder<List<Note>>(
                    future: databaseRepository
                        .findNonLinkedNotesByExperiment(idExperiment),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error loading notes"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return SizedBox(
                          height: 50,
                          child: Center(child: Text("No notes available")),
                        );
                      }

                      List<Note> notes = snapshot.data!;
                      notes.sort((a, b) {
                        int minutesFromStartA = a.noteTime
                            .difference(experimentStartTime)
                            .inMinutes;
                        int minutesFromStartB = b.noteTime
                            .difference(experimentStartTime)
                            .inMinutes;
                        return minutesFromStartA.compareTo(minutesFromStartB);
                      });

                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 200.0,
                          maxWidth: MediaQuery.of(context).size.width * 0.9,
                          minHeight: 100.0,
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: notes.map((note) {
                              int minutesFromStart = note.noteTime
                                  .difference(experimentStartTime)
                                  .inMinutes;
                              String formattedTime =
                                  "$minutesFromStart (${note.noteTime.hour}:${note.noteTime.minute.toString().padLeft(2, '0')})";

                              return ListTile(
                                title: Text("Note at $formattedTime"),
                                subtitle: Text(
                                  note.noteText.length > 30
                                      ? "${note.noteText.substring(0, 30)}..."
                                      : note.noteText,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () {
                                  _showNoteDetailDialog(
                                      context, note, minutesFromStart);
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void _showNoteDetailDialog(
      BuildContext context, Note note, int minutesFromStart) {
    final databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);
    final TextEditingController noteController =
        TextEditingController(text: note.noteText);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Note Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Time: $minutesFromStart min"),
              SizedBox(height: 8),
              Text("Edit Note:"),
              SizedBox(height: 4),
              TextField(
                controller: noteController,
                maxLines: 4,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Chiude il dialog senza modifiche
              },
              child: Text("Close"),
            ),
            TextButton(
              onPressed: () async {
                // Crea una nuova istanza della nota con i dettagli aggiornati
                await databaseRepository.updateNote(
                  Note(
                    noteId: note.noteId,
                    noteText: noteController.text,
                    noteTime: DateTime.now(), // Aggiorna l'orario alla modifica
                    IDExperiment: note.IDExperiment,
                    dataId: note.dataId,
                    isLinkedToData: note.isLinkedToData,
                  ),
                );
                Navigator.of(context).pop(); // Chiude il dialog dei dettagli
                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(content: Text("Note updated successfully")),
                // );
              },
              child: Text(
                "Save",
                style: TextStyle(color: Colors.blue),
              ),
            ),
            TextButton(
              onPressed: () async {
                await databaseRepository.deleteNoteById(note.noteId!);
                Navigator.of(context)
                    .pop(); // Chiude il dialog dei dettagli della nota
                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(content: Text("Note deleted successfully")),
                // );
              },
              child: Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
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
