// ignore_for_file: non_constant_identifier_names

import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_eu.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_eu.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hypo.dart';
import 'package:gluclas_app/widget/confirmation_dialogs.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

// This page shows the choesen experiment stopped, it doesn't have the timer and it doesn't permit to insert new blood glucose values of glucose infusion rates

class ExperimentStopped extends StatefulWidget {
  const ExperimentStopped({super.key});
  static const routename = 'ExperimentStopped';

  @override
  State<ExperimentStopped> createState() => _ExperimentStopped();
}

class _ExperimentStopped extends State<ExperimentStopped> {
  _ExperimentStopped();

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

  @override
  Widget build(BuildContext context) {
    MediaQueryData mediaQueryData = MediaQuery.of(context);
    // Ottieni le dimensioni dello schermo
    Size screenSize = mediaQueryData.size;
    double screenWidth = screenSize.width;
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
            padding: const EdgeInsets.all(8),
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
              Divider(height: 10, color: GluclasAppThemeData.trasparentColor),

              // Blood Glucose Chart
              Consumer<DatabaseRepository>(
                builder: (context, dbr, child) {
                  return FutureBuilder(
                    future: dbr.findOneExperiment(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;

                        String typeOfClamp = data!.typeofclamp;

                        if (typeOfClamp == ExperimentStringsEn.hyperglycemic ||
                            typeOfClamp == ExperimentStringsIt.hyperglycemic ||
                            typeOfClamp == ExperimentStringsDe.hyperglycemic) {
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
                            child: BgChartHyper(dataPoints: dataPoints),
                          );
                        } else {
                          return const CircularProgressIndicator();
                        }
                      } else {
                        return const CircularProgressIndicator();
                      }
                    },
                  );
                },
              ),

              const Divider(height: 20, color: Colors.transparent),

              // Glucose Infusion Rate Chart
              Consumer<DatabaseRepository>(
                builder: (context, dbr, child) {
                  return FutureBuilder(
                    future: dbr.findOneExperiment(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;

                        String typeOfClamp = data!.typeofclamp;

                        if (typeOfClamp == ExperimentStringsEn.hyperglycemic ||
                            typeOfClamp == ExperimentStringsIt.hyperglycemic ||
                            typeOfClamp == ExperimentStringsDe.hyperglycemic) {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: GluclasAppThemeData.primaryColor,
                            child: GirChartHyper(
                              dataPointsActual: dataPointsActual,
                              dataPointsSuggested: dataPointsSuggested,
                            ),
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
                              dataPointsSuggested: dataPointsSuggested,
                            ),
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
                              dataPointsSuggested: dataPointsSuggested,
                            ),
                          );
                        } else if (typeOfClamp == ExperimentStringsEn.isoIV ||
                            typeOfClamp == ExperimentStringsIt.isoIV ||
                            typeOfClamp == ExperimentStringsDe.isoIV) {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: GluclasAppThemeData.primaryColor,
                            child: GirChartHyper(
                              dataPointsActual: dataPointsActual,
                              dataPointsSuggested: dataPointsSuggested,
                            ),
                          );
                        } else {
                          return const CircularProgressIndicator();
                        }
                      } else {
                        return const CircularProgressIndicator();
                      }
                    },
                  );
                },
              ),

              const Divider(height: 20, color: Colors.transparent),

              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                return FutureBuilder(
                    future: dbr.findLastExperimentDataByIdExp(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;
                        double LastMeasurementdb = data!.measurements;
                        String LastMeasurementdb_string =
                            LastMeasurementdb.toStringAsFixed(3);
                        DateTime LastMeasurementTimedb = data.time_measurement;
                        String hourandminutes_meas =
                            "${LastMeasurementTimedb.hour}:${LastMeasurementTimedb.minute.toString().padLeft(2, '0')}";

                        double LastSuggestedDosedb = data.suggested_dose;
                        String LastSuggestedDosedb_string =
                            LastSuggestedDosedb.toStringAsFixed(3);
                        double LastManualDosedb = data.manual_dose;
                        String LastManualDosedb_string =
                            LastManualDosedb.toStringAsFixed(3);
                        DateTime LastDataTimedb = data.time_dose;

                        String hourandminutes_dose =
                            "${LastDataTimedb.hour}:${LastDataTimedb.minute.toString().padLeft(2, '0')}";

                        bool selectedIsSuggested = data.selectedIsSuggested;

                        bool doseAlreadyInserted =
                            prefs.getDoseAlreadyInserted();

                        return SingleChildScrollView(
                            child: Container(
                          color: GluclasAppThemeData.primaryColor,
                          // height: MediaQuery.of(context).size.height * (0.05),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Last measurement Card, shows the last blood glucose measurement and the time of the measurement.
                              Expanded(
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  elevation: 5,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Text(
                                          isEnglish
                                              ? ExperimentStringsEn.lastBG
                                              : isItalian
                                                  ? ExperimentStringsIt.lastBG
                                                  : ExperimentStringsDe.lastBG,
                                          style: TextStyle(
                                              fontSize: GluclasAppThemeData
                                                  .smallerFontSize),
                                        ),
                                        Text(
                                          LastMeasurementdb_string,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: GluclasAppThemeData
                                                .smallerFontSize,
                                          ),
                                        ),
                                        Text(
                                          isEnglish
                                              ? ExperimentStringsEn.at
                                              : isItalian
                                                  ? ExperimentStringsIt.at
                                                  : ExperimentStringsDe.at,
                                          style: TextStyle(
                                              fontSize: GluclasAppThemeData
                                                  .smallerFontSize),
                                        ),
                                        Text(
                                          hourandminutes_meas,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: GluclasAppThemeData
                                                .smallerFontSize,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Last dose Card, shows the last glucose infusion rate and the time of the dose.
                              Expanded(
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  elevation: 5,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Text(
                                          doseAlreadyInserted
                                              ? isEnglish
                                                  ? ExperimentStringsEn.lastGIR
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .lastGIR
                                                      : ExperimentStringsDe
                                                          .lastGIR
                                              : '',
                                          style: TextStyle(
                                              fontSize: GluclasAppThemeData
                                                      .smallerFontSize -
                                                  1),
                                        ),
                                        Text(
                                          doseAlreadyInserted
                                              ? (selectedIsSuggested
                                                  ? LastSuggestedDosedb_string
                                                  : LastManualDosedb_string)
                                              : isEnglish
                                                  ? ExperimentStringsEn.noGIR
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .noGIR
                                                      : ExperimentStringsDe
                                                          .noGIR,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: GluclasAppThemeData
                                                    .smallerFontSize -
                                                1,
                                          ),
                                        ),
                                        Text(
                                          doseAlreadyInserted
                                              ? isEnglish
                                                  ? ExperimentStringsEn.at
                                                  : isItalian
                                                      ? ExperimentStringsIt.at
                                                      : ExperimentStringsDe.at
                                              : '',
                                          style: TextStyle(
                                              fontSize: GluclasAppThemeData
                                                  .smallerFontSize),
                                        ),
                                        Text(
                                          doseAlreadyInserted
                                              ? hourandminutes_dose
                                              : '',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: GluclasAppThemeData
                                                .smallerFontSize,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ));
                      } else {
                        return SingleChildScrollView(
                            child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                                child: Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 5,
                                    child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              Text(
                                                isEnglish
                                                    ? ExperimentStringsEn.noBG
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
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    elevation: 5,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text(
                                            isEnglish
                                                ? ExperimentStringsEn.noGIR
                                                : isItalian
                                                    ? ExperimentStringsIt.noGIR
                                                    : ExperimentStringsDe.noGIR,
                                            style: TextStyle(
                                                fontSize: GluclasAppThemeData
                                                    .smallerFontSize),
                                          ),
                                        ],
                                      ),
                                    )))
                          ],
                        ));
                      }
                    });
              })
            ],
          ),
        ),
      ),
    );
  }
}
