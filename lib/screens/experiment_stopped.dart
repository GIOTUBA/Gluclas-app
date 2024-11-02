// ignore_for_file: non_constant_identifier_names

import 'dart:async';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_iso-iv_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:permission_handler/permission_handler.dart';

// This page shows the choesen experiment stopped, it doesn't have the timer and it doesn't permit to insert new blood glucose values of glucose infusion rates

class ExperimentStopped extends StatefulWidget {
  const ExperimentStopped({super.key});
  static const routename = 'ExperimentStopped';

  @override
  State<ExperimentStopped> createState() => _ExperimentStopped();
}

class _ExperimentStopped extends State<ExperimentStopped> {
  _ExperimentStopped();
  ZoomableController zoomController = ZoomableController();

  List<FlSpot> dataPoints = [];
  List<FlSpot> dataPointsActual = [];
  List<FlSpot> dataPointsSuggested = [];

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // <- default icon name is @mipmap/ic_launcher
    });
  }

  Future<DateTime?> fetchTstart(int idExp) async {
    ExperimentInfo? exp =
        await Provider.of<DatabaseRepository>(context, listen: false)
            .findOneExperiment(idExp);
    return exp?.tStart;
  }

  @override
  Widget build(BuildContext context) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    var prefs = Provider.of<Preferences>(context, listen: false);

    int idExp = prefs.getIdExperiment();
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
                            future: dbr.findLastExperimentDataByIdExpNotDeleted(
                                idExp), // da cambiare provider in db per trovare ultimo dato sennò al restart non trova dati. HO TOLO LA RICHIESTA DI IDDATA TATNO SI PRENDE COMUNQUE L'ULTIMO DATO DELL'ESPERIMENTO SOLO CON L'IDEXP
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                final data = snapshot.data;

                                double LastMeasurementdb = data!.measurements;
                                String LastMeasurementdb_string =
                                    LastMeasurementdb == -1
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
                var prefs = Provider.of<Preferences>(context, listen: false);
                int idExp = prefs.getIdExperiment();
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

// Funzione per salvare i dati in un file CSV

// All'interno della tua funzione
  Future<void> _exportDataToCSV(ExperimentInfo info, List<ExperimentData> data,
      BuildContext context) async {
    if (!mounted) return; // Verifica se il widget è montato

    var prefs = Provider.of<Preferences>(context, listen: false);
    int IdExp = prefs.getIdExperiment();
    DateTime tStart = info.tStart;
    // tStart = DateTime(info.tStart.year, info.tStart.month, info.tStart.day,
    //     info.tStart.hour, info.tStart.minute);

    // Crea i dati per il CSV
    List<List<dynamic>> csvData = [
      [
        'Time from start [min]',
        'BG time',
        'OGTT BG value [mmol/l]',
        'BG [mmol/l]',
        'GIR time',
        'GIR actual [ml/h]',
        'GIR suggested [ml/h]',
        'BG Modified',
        'GIR Modified'
      ],
      ...data.map((row) {
        int minutesFromStartBG =
            row.time_measurement.difference(tStart).inMinutes;
        List<double> ogttValues = info.ogtt_curve
            .split(',')
            .where((value) =>
                double.tryParse(value) != null) // Filtra solo i valori numerici
            .map((value) => double.parse(value))
            .toList();

        return [
          minutesFromStartBG,
          "${row.time_measurement.hour}:${row.time_measurement.minute.toString().padLeft(2, '0')}",
          minutesFromStartBG + 10 < ogttValues.length
              ? ogttValues[minutesFromStartBG + 10].toStringAsFixed(2)
              : "N/A",
          row.measurements == -1 ? "Not Available" : row.measurements,
          "${row.time_dose.hour}:${row.time_dose.minute.toString().padLeft(2, '0')}",
          row.manual_dose.toStringAsFixed(0),
          row.suggested_dose == -77
              ? "suggestion off"
              : row.suggested_dose.toStringAsFixed(0),
          row.isModifiedBG,
          row.isModifiedGIR
        ];
      })
    ];

    // Converti i dati in formato CSV
    String csvString =
        const ListToCsvConverter(fieldDelimiter: ';').convert(csvData);

    // await requestStoragePermission();

    // Ottieni il percorso della cartella dedicata alla tua app
    // Ottieni il percorso della cartella dedicata alla tua app
    Directory? directory;
    if (Platform.isAndroid) {
      directory =
          Directory('/storage/emulated/0/Download/ExperimentDataGluclas');
    } else {
      directory =
          await getApplicationDocumentsDirectory(); // Fallback per altre piattaforme
    }

    // Verifica se la directory esiste, altrimenti creala
    if (!(await directory!.exists())) {
      await directory.create(recursive: true);
    }

    // Definisci il percorso del file
    final filePath = '${directory!.path}/experiment_data$IdExp.csv';
    File file = File(filePath);

    await Permission.manageExternalStorage.request();

    // Verifica se il file esiste già
    if (await file.exists()) {
      String newFileName =
          'experiment_data$IdExp${DateTime.now().millisecondsSinceEpoch}.csv';
      file = File('${directory.path}/$newFileName');
    }

    // Scrivi il CSV su file
    await file.writeAsString(csvString);

    // Verifica se il file esiste e mostra un messaggio di conferma
    if (await file.exists()) {
      if (mounted) {
        // Verifica di nuovo che il widget sia ancora montato
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Data exported to ${directory.path}'),
          ),
        );
      }
    } else {
      if (mounted) {
        // Verifica che il widget sia montato prima di usare context
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Failed to save the file.'),
          ),
        );
      }
    }
  }

  Future<void> _exportDataToCSVFinalAndFull(ExperimentInfo info,
      List<ExperimentData> data, BuildContext context) async {
    if (!mounted) return;

    var prefs = Provider.of<Preferences>(context, listen: false);
    int IdExp = prefs.getIdExperiment();
    DateTime tStart = info.tStart;

    // Filtra per ottenere solo l'ultima versione di ciascun dato
    Map<int, ExperimentData> latestDataMap = {};
    for (var expData in data) {
      // Aggiungi il controllo per `isDeleted`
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

    // Funzione per convertire i dati finali in formato CSV
    List<List<dynamic>> prepareCsvDataFinal(List<ExperimentData> dataset) {
      List<double> ogttValues = info.ogtt_curve
          .split(',')
          .where((value) => double.tryParse(value) != null)
          .map((value) => double.parse(value))
          .toList();

      return [
        [
          'Time from start [min]',
          'BG time',
          'OGTT BG value [mmol/l]',
          'BG [mmol/l]',
          'GIR time',
          'GIR actual [ml/h]',
          'GIR suggested [ml/h]',
          // 'Note'
        ],
        ...dataset.map((row) {
          int minutesFromStartBG =
              row.time_measurement.difference(tStart).inMinutes;
          return [
            minutesFromStartBG,
            "${row.time_measurement.hour}:${row.time_measurement.minute.toString().padLeft(2, '0')}",
            minutesFromStartBG + 10 < ogttValues.length
                ? ogttValues[minutesFromStartBG + 10].toStringAsFixed(2)
                : "N/A",
            row.measurements == -1 ? "Not Available" : row.measurements,
            "${row.time_dose.hour}:${row.time_dose.minute.toString().padLeft(2, '0')}",
            row.manual_dose.toStringAsFixed(0),
            row.suggested_dose == -77
                ? "suggestion off"
                : row.suggested_dose.toStringAsFixed(0),
            // row.note
          ];
        })
      ];
    }

    // Funzione per convertire i dati completi in formato CSV con colonne aggiuntive
    List<List<dynamic>> prepareCsvDataFull(List<ExperimentData> dataset) {
      List<double> ogttValues = info.ogtt_curve
          .split(',')
          .where((value) => double.tryParse(value) != null)
          .map((value) => double.parse(value))
          .toList();

      return [
        [
          'Time from start [min]',
          'BG time',
          'OGTT BG value [mmol/l]',
          'BG [mmol/l]',
          'GIR time',
          'GIR actual [ml/h]',
          'GIR suggested [ml/h]',
          'BG Modified',
          'GIR Modified',
          'isDeleted',
          // 'Note'
        ],
        ...dataset.map((row) {
          int minutesFromStartBG =
              row.time_measurement.difference(tStart).inMinutes;
          return [
            minutesFromStartBG,
            "${row.time_measurement.hour}:${row.time_measurement.minute.toString().padLeft(2, '0')}",
            minutesFromStartBG + 10 < ogttValues.length
                ? ogttValues[minutesFromStartBG + 10].toStringAsFixed(2)
                : "N/A",
            row.measurements == -1 ? "Not Available" : row.measurements,
            "${row.time_dose.hour}:${row.time_dose.minute.toString().padLeft(2, '0')}",
            row.manual_dose.toStringAsFixed(0),
            row.suggested_dose == -77
                ? "suggestion off"
                : row.suggested_dose.toStringAsFixed(0),
            row.isModifiedBG,
            row.isModifiedGIR,
            row.isDeleted,
            // row.note
          ];
        })
      ];
    }

    String csvStringFinal = const ListToCsvConverter(fieldDelimiter: ';')
        .convert(prepareCsvDataFinal(filteredData));
    String csvStringFull = const ListToCsvConverter(fieldDelimiter: ';')
        .convert(prepareCsvDataFull(data));

    // Salvataggio dei file
    Directory? directory;
    if (Platform.isAndroid) {
      directory =
          Directory('/storage/emulated/0/Download/ExperimentDataGluclas');
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (!(await directory!.exists())) {
      await directory.create(recursive: true);
    }

    // Salva il file con i dati finali
    final filePathFinal = '${directory.path}/ExperimentData${IdExp}Final.csv';
    File fileFinal = File(filePathFinal);
    if (await fileFinal.exists()) {
      print("zaoo");
      await fileFinal.delete(); // Rimuove il file se esiste
    }

    await fileFinal.writeAsString(csvStringFinal);

    // Salva il file con tutti i dati
    final filePathFull = '${directory.path}/ExperimentData${IdExp}Full.csv';
    File fileFull = File(filePathFull);

    if (await fileFull.exists()) {
      await fileFull.delete(); // Rimuove il file se esiste
    }

    await fileFull.writeAsString(csvStringFull);

    if (mounted) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text('Data exported to ${directory.path}'),
        ),
      );
    }
  }

  Future<bool> requestStoragePermission() async {
    PermissionStatus status = await Permission.storage.request();
    if (status.isGranted) {
      return true; // Permesso concesso
    } else if (status.isDenied) {
      // Permesso negato ma non permanentemente
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
            content: Text('Storage permission is required to save the file.')),
      );
      return false;
    } else if (status.isPermanentlyDenied) {
      // Permesso permanentemente negato, mostra un dialog per indirizzare l'utente alle impostazioni
      openAppSettings(); // Questo apre le impostazioni dell'app per modificare i permessi
      return false;
    }
    return false;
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

                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 200.0,
                          maxWidth: MediaQuery.of(context).size.width * 0.9,
                          minHeight: 100.0,
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: SingleChildScrollView(
                          child: Wrap(
                            children: [
                              _buildDataTable(snapshot.data!, experimentInfo),
                            ],
                          ),
                        ),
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
                      _exportDataToCSVFinalAndFull(info, data, context);
                    } else {
                      // Gestisci caso in cui info è null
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

  Future<List<ExperimentData>> _fetchExperimentData(
      DatabaseRepository dbr, int idExperiment) async {
    return await dbr.findExperimentData(idExperiment);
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
                " $minutesFromStartBG (${experimentData.time_measurement.hour}:${experimentData.time_measurement.minute.toString().padLeft(2, '0')})",
                style: TextStyle(color: Colors.blueGrey),
              )),
              if (experimentInfo.typeofclamp == ExperimentStringsEn.isoIV)
                DataCell(Text(
                  minutesFromStartBG + 10 < ogttValues.length
                      ? ogttValues[minutesFromStartBG + 10].toStringAsFixed(2)
                      : "N/A",
                  style: TextStyle(color: Colors.blueGrey),
                )),
              DataCell(Text(
                experimentData.measurements == -1
                    ? "Not Available"
                    : experimentData.measurements.toString(),
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(Text(
                "$minutesFromStartGIR (${experimentData.time_dose.hour}:${experimentData.time_dose.minute.toString().padLeft(2, '0')})",
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(Text(
                experimentData.manual_dose.toStringAsFixed(0),
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(Text(
                experimentData.suggested_dose == -77
                    ? isEnglish
                        ? ExperimentStringsEn.suggestionOFF
                        : isItalian
                            ? ExperimentStringsIt.suggestionOFF
                            : ExperimentStringsDe.suggestionOFF
                    : experimentData.suggested_dose.toStringAsFixed(0),
                style: TextStyle(color: Colors.blueGrey),
              )),
              // DataCell(
              //   experimentData.note.isNotEmpty
              //       ? IconButton(
              //           icon: Icon(Icons.note, color: Colors.blue),
              //           onPressed: () {
              //             showDialog(
              //               context: context,
              //               builder: (BuildContext context) {
              //                 return AlertDialog(
              //                   title: Text("Note"),
              //                   content: Text(experimentData.note),
              //                   actions: [
              //                     TextButton(
              //                       onPressed: () {
              //                         Navigator.of(context).pop();
              //                       },
              //                       child: Text("Close"),
              //                     ),
              //                   ],
              //                 );
              //               },
              //             );
              //           },
              //         )
              //       : SizedBox.shrink(),
              // ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
