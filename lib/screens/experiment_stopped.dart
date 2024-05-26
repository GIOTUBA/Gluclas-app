// ignore_for_file: non_constant_identifier_names

import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_eu.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_eu.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hypo.dart';
import 'package:gluclas_app/widget/confirmation_dialogs.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data.dart';

class ExperimentStopped extends StatefulWidget {
  const ExperimentStopped({super.key});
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
  int remainingSeconds = 300;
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

  Widget build(BuildContext context) {
    MediaQueryData mediaQueryData = MediaQuery.of(context);
    // Ottieni le dimensioni dello schermo
    Size screenSize = mediaQueryData.size;
    double screenWidth = screenSize.width;
    var prefs = Provider.of<Preferences>(context, listen: false);

    int idExp = prefs.getIdExperiment();

    return Scaffold(
        backgroundColor: const Color.fromRGBO(245, 245, 220, 1.0),
        appBar: AppBar(
          backgroundColor: const Color.fromRGBO(245, 245, 220, 1.0),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.backspace),
              tooltip: 'back',
              onPressed: () => ConfirmationDialogs.showConfirmationDialog(
                  context), //MODIFICA QUA
            ),
          ],
        ),

        /// BODY ////
        body: Center(
          child: FractionallySizedBox(
              child: ListView(
            padding: const EdgeInsets.all(8),
            children: <Widget>[
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(children: [
                    Text('Experiment Stopped',
                        style: TextStyle(fontSize: 20, color: Colors.red)),
                  ]),
                ],
              ),
              const Divider(
                  height: 10,
                  color: Colors.transparent), // Aggiungi uno spazio di 10 pixel

              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                return FutureBuilder(
                    future: dbr.findOneExperiment(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;

                        String typeOfClamp = data!.typeofclamp;

                        if (typeOfClamp == 'Hyperglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: BgChartHyper(dataPoints: dataPoints),
                          );
                        } else if (typeOfClamp == 'Euglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: BgChartEu(dataPoints: dataPoints),
                          );
                        } else if (typeOfClamp == 'Hypoglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: BgChartHypo(dataPoints: dataPoints),
                          );
                        } else {
                          return const CircularProgressIndicator();
                        }
                      } else {
                        return const CircularProgressIndicator();
                      }
                    });
              }),

              const Divider(height: 20, color: Colors.transparent),

              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                return FutureBuilder(
                    future: dbr.findOneExperiment(idExp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data;

                        String typeOfClamp = data!.typeofclamp;

                        if (typeOfClamp == 'Hyperglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: GirChartHyper(
                                dataPointsActual: dataPointsActual,
                                dataPointsSuggested: dataPointsSuggested),
                          );
                        } else if (typeOfClamp == 'Euglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: GirChartEu(
                                dataPointsActual: dataPoints,
                                dataPointsSuggested: dataPointsSuggested),
                          );
                        } else if (typeOfClamp == 'Hypoglycemic Clamp') {
                          return Container(
                            height: MediaQuery.of(context).size.height * 0.27,
                            color: const Color.fromRGBO(245, 245, 220, 1.0),
                            child: GirChartHypo(
                                dataPointsActual: dataPoints,
                                dataPointsSuggested: dataPointsSuggested),
                          );
                        } else {
                          return const CircularProgressIndicator();
                        }
                      } else {
                        return const CircularProgressIndicator();
                      }
                    });
              }),

              const Divider(height: 20, color: Colors.transparent),

              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                return FutureBuilder(
                    future: dbr.findLastExperimentDataByIdExp(
                        idExp), // da cambiare provider in db per trovare ultimo dato sennò al restart non trova dati. HO TOLO LA RICHIESTA DI IDDATA TATNO SI PRENDE COMUNQUE L'ULTIMO DATO DELL'ESPERIMENTO SOLO CON L'IDEXP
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

                        return Container(
                          width: screenWidth * 0.25,
                          height: 70,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    "Last BG measurement (mg/dl) :  ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  Text(
                                    LastMeasurementdb_string,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10),
                                  ),
                                  const Text(
                                    "       At:   ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  Text(
                                    "$hourandminutes_meas     ",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Text(
                                    "Last IV glucose infusion (g/min):   ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  Text(
                                    selectedIsSuggested
                                        ? LastSuggestedDosedb_string //se è true
                                        : LastManualDosedb_string,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const Text(
                                    "        At:   ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  Text(
                                    hourandminutes_dose,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      } else {
                        return Container(
                          width: screenWidth * 0.25,
                          height: 70,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "No BG measurement found   ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    "No IV glucose infusion found",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }
                    });
              })
            ],
          )),
        ),
        drawer: Drawer(
            backgroundColor: const Color.fromRGBO(245, 245, 220, 1.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                  return FutureBuilder(
                      future: dbr.findOneExperiment(idExp),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          final data = snapshot.data;
                          String pzId = data!.pzId;
                          String pzgender = data.pzgender;
                          int pzage = data.pzage;
                          int pzweight = data.pzweight;
                          int pzheight = data.pzheight;
                          String pzgroup = data.pzgroup;
                          return Column(
                            children: [
                              ListTile(
                                title: Text('Experiment $idExp'),
                              ),
                              SizedBox(height: 10),
                              ListTile(
                                title: Text('Patient ID'),
                                subtitle: Text('$pzId'),
                              ),
                              ListTile(
                                title: Text('Patient Group'),
                                subtitle: Text('$pzgroup'),
                              ),
                              ListTile(
                                title: Text('Gender'),
                                subtitle: Text('$pzgender'),
                              ),
                              ListTile(
                                title: Text('Age'),
                                subtitle: Text(pzage == 0
                                    ? 'Not inserted'
                                    : '$pzage Years'),
                              ),
                              ListTile(
                                title: Text('Height'),
                                subtitle: Text(pzheight == 0
                                    ? 'Not inserted'
                                    : '$pzheight cm'),
                              ),
                              ListTile(
                                title: Text('Weight'),
                                subtitle: Text(pzweight == 0
                                    ? 'Not inserted'
                                    : '$pzweight Kg'),
                              ),
                            ],
                          );
                        } else {
                          return const CircularProgressIndicator();
                        }
                      });
                })
              ],
            )));
  }
}

// Funzione per mostrare il dialogo di conferma
void showConfirmationDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      var prefs = Provider.of<Preferences>(context, listen: false);
      return AlertDialog(
        title: const Text('Confirm'),
        content: const Text('Are you sure you want to go back?'),
        actions: <Widget>[
          ElevatedButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop(); // Chiudi il dialogo
            },
          ),
          ElevatedButton(
            child: const Text('Yes'),
            onPressed: () {
              prefs.saveIsExperiment(false);
              prefs.setSuggestionOn(false);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            },
          ),
        ],
      );
    },
  );
}

//////////////7 ALERT DIALOG PER INSERIRE LA MISURA //////////////////

List<int> returnRemainingTime(DateTime tStart, DateTime t_riapertura) {
  int differenza_secondi = t_riapertura.difference(tStart).inSeconds;
  int tc = 300; // Tempo di campionamento in secondi
  int prossimo_tic = (differenza_secondi / tc).ceil() * tc;
  int secondi_mancanti = prossimo_tic - differenza_secondi;
  double ticGlobalFromTheBeginningDouble = ((prossimo_tic / tc) - 1) * 5;
  int ticGlobalFromTheBeginning = ticGlobalFromTheBeginningDouble.toInt();
  return [secondi_mancanti, ticGlobalFromTheBeginning];
}
