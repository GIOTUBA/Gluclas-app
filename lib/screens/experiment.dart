// ignore_for_file: non_constant_identifier_names
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/app_provider.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/models/daos/experiment_data_dao.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_eu.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_chart.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_eu.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hyper.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_chart_hypo.dart';
import 'package:gluclas_app/widget/charts/gir_charts/gir_iso-iv_chart.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:gluclas_app/widget/confirmation_dialogs.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:csv/csv.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';
import 'package:gluclas_app/main.dart';
import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/PID.dart';
import 'package:gluclas_app/widget/confirmation_dialogs.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:lite_rolling_switch/lite_rolling_switch.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';

class Experiment extends StatefulWidget {
  const Experiment({super.key});
  static const routename = 'Experiment';

  State<Experiment> createState() => _Experiment();
}

class _Experiment extends State<Experiment> {
  late PIDController pidController;
  double globalMinX = -1;
  double globalMaxX = 80;

  void updateZoomRange(double newMinX, double newMaxX) {
    setState(() {
      globalMinX = newMinX;
      globalMaxX = newMaxX;
    });
  }

  _Experiment();
  ZoomableController zoomController = ZoomableController();

  final CountdownController _controller = CountdownController(autoStart: true);
  final CountdownController _measurementdialogTimerController =
      CountdownController(autoStart: false);

  final CountdownController _dosedialogTimerController =
      CountdownController(autoStart: false);

  late DatabaseRepository repository;
  AudioPlayer _player = AudioPlayer(); // Istanza per riprodurre l'audio

  Timer? _timer;

  List<FlSpot> dataPoints = [];
  List<FlSpot> dataPointsActual = [];
  List<FlSpot> dataPointsSuggested = [];

  dynamic selected;
  bool isCounting = false;
  int counter = 1;
  DateTime time_measurement = DateTime.now();
  DateTime time_dose = DateTime.now();

  //variabili per la gestione della chiusura manuale dell'alert new measurment
  bool _measurementDialogClosedManually = false;
  bool _doseDialogClosedManually = false;
  bool _doseInserted = false;
  bool _dosedialog = false;
  bool measurementInserted = false;
  bool doseInserted = false;
  int _idData = 0;

  //// SAMPLING TIME

  int samplingTime = 300;

  //// SAMPLING TIME

  int remainingSeconds = 0;
  int duration_measurmentDialog = 60;
  int duration_doseDialog = 60;
  bool scelgoio = false;

  late int timeFromStart = 0; // Tempo dall'inizio dell'esperimento

  // Inizializza GoogleSignIn con l'ambito per Drive
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveFileScope],
  );
  GoogleSignInAccount? _googleUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance?.addPostFrameCallback((_) {
      showMeasurementDialog(context);
      // fetchTstart(Provider.of<appProvider>(context, listen: false).ID);
      fetchAllExp();
      // fetchLastTwoExp(Provider.of<appProvider>(context, listen: false).ID);
      // fetchExpData(Provider.of<appProvider>(context, listen: false).ID);
      repository = Provider.of<DatabaseRepository>(context, listen: false);
      pidController = PIDController(0, 0, 0, 0, 5, 0);
      _fetchTimeFromStart();
      // _startTimer();
      _googleUser = _googleSignIn.currentUser;
    });
  }

  Future<int> getTimeFromStart(BuildContext context) async {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();
    DateTime now = DateTime.now();

    // Fetch tStart from the database
    DateTime? tStart = await fetchTstart(idExp);

    if (tStart == null) {
      return 0; // Default to 0 if no start time is found
    }

    // Calculate the difference in seconds
    int differenceInSeconds = now.difference(tStart).inSeconds;

    // Convert to minutes and round down
    int time_from_start = (differenceInSeconds / 60).floor();

    // To ensure precision, return minutes since the start, adjusting by 1 minute if we're into a new minute
    // if (differenceInSeconds % 60 != 0) {
    //   time_from_start += 1;
    // }

    print("questo è now $now");
    print("questo è tStart $tStart");
    print("questo è difference in minutes ${time_from_start}");

    return time_from_start;
  }

  Future<void> _fetchTimeFromStart() async {
    int time = await getTimeFromStart(context);
    setState(() {
      timeFromStart = time;
    });
  }

  Future<void> _playSound() async {
    await _player.play(AssetSource('sounds/beep-07a.mp3'),
        volume: 0.1); // Imposta isLocal: true per caricare l'asset locale
  }

  // // Timer che aggiorna ogni minuto
  // void _startTimer() async {
  //   var prefs = Provider.of<Preferences>(context, listen: false);
  //   int idExp = prefs.getIdExperiment();
  //   DateTime? tStart = await fetchTstart(idExp);

  //   // Sincronizza subito il tempo
  //   _fetchTimeFromStart();

  //   // Calcola il tempo rimanente fino al prossimo minuto
  //   int secondsRemaining = returnRemainingTime(tStart!, DateTime.now(), 60)[0];
  //   print("secondsRemaining: $secondsRemaining");

  //   // Aspetta fino al prossimo minuto per sincronizzare il timer
  //   await Future.delayed(Duration(seconds: secondsRemaining + 2));

  //   // Avvia il timer periodico ogni minuto
  //   _timer = Timer.periodic(Duration(minutes: 1), (timer) {
  //     _fetchTimeFromStart(); // Aggiorna il tempo ogni minuto
  //   });
  // }

  Future<List<ExperimentInfo?>> fetchAllExp() {
    return Provider.of<DatabaseRepository>(context, listen: false)
        .findAllExperiment();
  }

  Future<DateTime?> fetchTstart(int idExp) async {
    ExperimentInfo? exp =
        await Provider.of<DatabaseRepository>(context, listen: false)
            .findOneExperiment(idExp);
    return exp?.tStart;
  }

  Future<List<ExperimentData?>> fetchExpData(int idExp) {
    return Provider.of<DatabaseRepository>(context, listen: false)
        .findExperimentData(idExp);
  }

  @override
  void dispose() {
    // Assicurati di fermare il timer quando il widget viene distrutto
    // _timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();

    bool isFirstRun = prefs.getIsFirstRun();
    bool showSecondCountdown = false;
    bool showThirdCountdown = false;
    DateTime t_riapertura = DateTime.now();
    bool suggestionON = prefs.getSuggestionOn();
    final dialogs = ConfirmationDialogs(
      _controller,
      _measurementdialogTimerController,
      _dosedialogTimerController,
    );

    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // print("screenWidth: $screenWidth");
    // print("screenHeight: $screenHeight");
    //

    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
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
                  dialogs.showConfirmationDialogBack(context), //MODIFICA QUA
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: GluclasAppThemeData.primaryColor,
          selectedFontSize: GluclasAppThemeData.smallestFontSize,
          items: [
            BottomNavigationBarItem(
              icon: LiteRollingSwitch(
                value: suggestionON,
                width: screenHeight / 784 * 100,
                textOn: 'ON',
                textOff: 'OFF',
                colorOn: GluclasAppThemeData.secondaryColor,
                colorOff: GluclasAppThemeData.fourthColor,
                iconOn: Icons.lightbulb_outline,
                iconOff: Icons.power_settings_new,
                animationDuration: const Duration(milliseconds: 300),
                onChanged: (bool value) {
                  setState(() {
                    suggestionON = value;
                    prefs.setSuggestionOn(suggestionON);
                  });
                },
                onDoubleTap: () {},
                onSwipe: () {},
                onTap: () {},
              ),
              label: (isEnglish
                  ? ExperimentStringsEn.suggestion
                  : isItalian
                      ? ExperimentStringsIt.suggestion
                      : ExperimentStringsDe.suggestion),
            ),
            BottomNavigationBarItem(
              backgroundColor: GluclasAppThemeData.textColor,
              label: isEnglish
                  ? ExperimentStringsEn.add
                  : isItalian
                      ? ExperimentStringsIt.add
                      : ExperimentStringsDe.add,
              icon: FloatingActionButton(
                backgroundColor: GluclasAppThemeData.textColor,
                onPressed: () {
                  setState(() {});
                },
                elevation: 6,
                child: DropdownButtonHideUnderline(
                  child: PopupMenuButton<String>(
                    icon: Container(
                      //padding: EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: GluclasAppThemeData
                            .textColor, // Colore verde per il bottone "+"
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        size: screenHeight /
                            784 *
                            30.0, // Dimensione più grande per l'icona "+"
                        color: GluclasAppThemeData
                            .tertiaryColor, // Colore bianco per l'icona "+"
                      ),
                    ),
                    itemBuilder: (BuildContext context) {
                      return [
                        isEnglish
                            ? ExperimentStringsEn.addMeasurement
                            : isItalian
                                ? ExperimentStringsIt.addMeasurement
                                : ExperimentStringsDe.addMeasurement,
                        "See suggestion and add infusion",
                        "Ask suggestion without BG",
                      ].map((String choice) {
                        return PopupMenuItem<String>(
                          value: choice,
                          child: Text(choice),
                        );
                      }).toList();
                    },
                    onSelected: (String choice) async {
                      // Azioni da eseguire quando un elemento viene selezionato
                      if (choice == ExperimentStringsEn.addMeasurement ||
                          choice == ExperimentStringsIt.addMeasurement ||
                          choice == ExperimentStringsDe.addMeasurement) {
                        //se c'è già un measurement associato a quel tempo
                        //(prenod measurement da provider)

                        showMeasurementDialog(context);
                        _measurementDialogClosedManually = false;
                      } else if (choice == "See suggestion and add infusion") {
                        if (!doseInserted && measurementInserted) {
                          //se non ho ancora inserito dose e ho già inserito measure
                          showDoseDialog(context);
                        } else {
                          Fluttertoast.showToast(
                            msg:
                                'Error: Infusion already inserted or Measurement missing.',
                            toastLength: Toast.LENGTH_LONG,
                            gravity: ToastGravity.BOTTOM,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        }
                      } else if (choice == "Ask suggestion without BG") {
                        if (prefs.getSuggestionOn()) {
                          measurementInserted = true;
                          print("measurementInserted: $measurementInserted");
                          print("doseInserted: $doseInserted");
                          if (!doseInserted && measurementInserted) {
                            showConfirmationDialogWithoutBG(context);
                          } else {
                            Fluttertoast.showToast(
                              msg: 'Error: Infusion already inserted',
                              toastLength: Toast.LENGTH_LONG,
                              gravity: ToastGravity.BOTTOM,
                              backgroundColor: GluclasAppThemeData.errorColor,
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
                          }
                        } else {
                          Fluttertoast.showToast(
                            msg: 'Activate the suggestion to use this function',
                            toastLength: Toast.LENGTH_LONG,
                            gravity: ToastGravity.BOTTOM,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        }
                      }
                    },
                    offset: Offset(0, -screenHeight / 784 * 120),
                  ),
                ),
              ),
            ),
            BottomNavigationBarItem(
                icon:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  //  Spacer(), //agiungine un altro se llo vuoi più a destra
                  IconButton(
                    icon: const Icon(Icons.stop_circle_outlined),

                    color: GluclasAppThemeData.fourthColor,
                    // tooltip: 'stop',
                    onPressed: () => dialogs.showConfirmationDialogStopped(
                        context, repository, idExp),
                    iconSize: screenHeight / 784 * 50,
                  ),
                ]),
                label: ('Stop')),
          ],
          // hasNotch: true,
          //fabLocation: StylishBarFabLocation.end,
        ),
        body: Container(
          color: GluclasAppThemeData.primaryColor,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          //scrollDirection: Axis.vertical,
          //controller: controller,
          child: SingleChildScrollView(
            child: Column(
              children: [
                /// BODY ////
                SizedBox(
                    height: MediaQuery.of(context).size.height * (0.1),
                    // print("height: ${MediaQuery.of(context).size.height}"),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                      isEnglish
                                          ? ExperimentStringsEn.newMeasurementIn
                                          : isItalian
                                              ? ExperimentStringsIt
                                                  .newMeasurementIn
                                              : ExperimentStringsDe
                                                  .newMeasurementIn,
                                      style: TextStyle(
                                          fontSize: GluclasAppThemeData
                                              .smallFontSize)),
                                ]),
                            Padding(
                              padding:
                                  EdgeInsets.only(left: screenHeight / 784 * 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  //////////FIRST COUNTDOWN /////////////
                                  ///
                                  Consumer<DatabaseRepository>(
                                    builder: (context, dbr, child) {
                                      return FutureBuilder<
                                          List<ExperimentInfo?>>(
                                        future: fetchAllExp(),
                                        builder: (context, snapshot) {
                                          if (snapshot.connectionState ==
                                              ConnectionState.done) {
                                            if (snapshot.hasData) {
                                              return FutureBuilder<DateTime?>(
                                                future: fetchTstart(idExp),
                                                builder:
                                                    (context, snapshotTstart) {
                                                  if (snapshotTstart
                                                          .connectionState ==
                                                      ConnectionState.done) {
                                                    if (snapshotTstart
                                                        .hasData) {
                                                      DateTime t_start =
                                                          snapshotTstart.data!;

                                                      if (isFirstRun == true) {
                                                        remainingSeconds =
                                                            samplingTime;
                                                        prefs.setIsFirstRun(
                                                            false);
                                                      } else {
                                                        List lista =
                                                            returnRemainingTime(
                                                                t_start,
                                                                t_riapertura.add(
                                                                    Duration(
                                                                        milliseconds:
                                                                            10)),
                                                                samplingTime);
                                                        remainingSeconds =
                                                            lista[0];
                                                      }
                                                      ExperimentInfo info =
                                                          snapshot.data![
                                                              idExp - 1]!;

                                                      // Aggiungiamo il FutureBuilder per prendere i dati dal DB
                                                      return FutureBuilder<
                                                          List<ExperimentData>>(
                                                        future: _fetchExperimentData(
                                                            dbr,
                                                            idExp), // Prendi i dati dell'esperimento
                                                        builder: (context,
                                                            snapshotExpData) {
                                                          if (snapshotExpData
                                                                  .connectionState ==
                                                              ConnectionState
                                                                  .done) {
                                                            if (snapshotExpData
                                                                .hasData) {
                                                              List<ExperimentData>
                                                                  data =
                                                                  snapshotExpData
                                                                      .data!; // I dati dell'esperimento

                                                              return Countdown(
                                                                controller:
                                                                    _controller,
                                                                seconds:
                                                                    remainingSeconds,
                                                                build: (BuildContext
                                                                        context,
                                                                    double
                                                                        time) {
                                                                  // SAVE TIMER IN SP
                                                                  int minutes =
                                                                      ((time % 3600) /
                                                                              60)
                                                                          .floor();
                                                                  int seconds =
                                                                      (time % 60)
                                                                          .floor();

                                                                  // Cambia il colore del timer in base al tempo rimanente
                                                                  Color timerColor = time >
                                                                          60
                                                                      ? Colors
                                                                          .black // verde se rimangono più di 60 secondi
                                                                      : GluclasAppThemeData
                                                                          .errorColor; // rosso se rimangono meno di 60 secondi

                                                                  if (time ==
                                                                      60) {
                                                                    _playSound();
                                                                  }

                                                                  return Text(
                                                                    '${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s',
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          GluclasAppThemeData.bigFontSize +
                                                                              4,
                                                                      color:
                                                                          timerColor,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  );
                                                                },
                                                                interval: const Duration(
                                                                    milliseconds:
                                                                        1000),
                                                                onFinished:
                                                                    () async {
                                                                  await Future.delayed(
                                                                      Duration(
                                                                          milliseconds:
                                                                              500));
                                                                  _controller
                                                                      .restart();
                                                                  _measurementdialogTimerController
                                                                      .restart();
                                                                  counter++;
                                                                  measurementInserted =
                                                                      false;
                                                                  doseInserted =
                                                                      false;

                                                                  if (!_measurementDialogClosedManually ||
                                                                      !_doseDialogClosedManually) {
                                                                    Navigator.of(
                                                                            context)
                                                                        .pop();
                                                                    showMeasurementDialog(
                                                                        context);
                                                                  } else {
                                                                    showMeasurementDialog(
                                                                        context);
                                                                    _measurementDialogClosedManually =
                                                                        false;
                                                                    _doseDialogClosedManually =
                                                                        false;
                                                                  }

                                                                  setState(
                                                                      () {});

                                                                  // Esporta i dati live ogni 5 minuti
                                                                  // Ottieni la directory esterna su Android

                                                                  // Carica il file su Google Drive
                                                                  // await uploadDataToDriveIfLoggedIn(
                                                                  //     csvFile);

                                                                  // Esporta i dati su CSV locale
                                                                  await _exportDataToCSVFinalAndFull(
                                                                      info,
                                                                      data,
                                                                      context);

                                                                  // // Ottieni la directory esterna
                                                                  // Directory?
                                                                  //     directory =
                                                                  //     await getExternalStorageDirectory();
                                                                  // if (directory !=
                                                                  //     null) {
                                                                  //   // Salva il file CSV
                                                                  //   final filePath =
                                                                  //       '${directory.path}/experiment_data$idExp.csv';
                                                                  //   File
                                                                  //       csvFile =
                                                                  //       File(
                                                                  //           filePath);
                                                                  // } else {
                                                                  //   print(
                                                                  //       'Error: Could not access external storage directory');
                                                                  // }
                                                                },
                                                              );
                                                            } else {
                                                              return const CircularProgressIndicator(); // In caso non ci siano dati
                                                            }
                                                          } else {
                                                            return const CircularProgressIndicator(); // In caso la fetch non sia ancora completata
                                                          }
                                                        },
                                                      );
                                                    } else {
                                                      return const CircularProgressIndicator();
                                                    }
                                                  } else {
                                                    return const CircularProgressIndicator();
                                                  }
                                                },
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

                                  ////////// SECOND COUTNDOWN //////////
                                  // Opacity(
                                  //   opacity: showSecondCountdown ? 1.0 : 0.0,
                                  //   child: Countdown(
                                  //     controller:
                                  //         _measurementdialogTimerController,
                                  //     seconds: duration_measurmentDialog,
                                  //     build:
                                  //         (BuildContext context, double time) {
                                  //       return Text(
                                  //         '${time.toStringAsFixed(1)}s',
                                  //         style: TextStyle(
                                  //           fontSize: GluclasAppThemeData
                                  //               .smallFontSize,
                                  //         ),
                                  //       );
                                  //     },
                                  //     interval:
                                  //         const Duration(milliseconds: 100),
                                  //     onFinished: () {
                                  //       //  _dialogTimerController.restart();
                                  //       //se non tocco niente
                                  //       if (!_measurementDialogClosedManually) {
                                  //         Navigator.of(context).pop();
                                  //         _measurementDialogClosedManually =
                                  //             true;
                                  //         _doseDialogClosedManually = true;
                                  //         //  _measurementdialogTimerController.restart();
                                  //       } else {
                                  //         _measurementDialogClosedManually =
                                  //             true;
                                  //         _doseDialogClosedManually = false;
                                  //         // _measurementdialogTimerController.restart();
                                  //       }
                                  //     },
                                  //   ),
                                  // ),

                                  // ////////////////////THIRD COUNTDOWN ////////////7
                                  // Opacity(
                                  //   opacity: showThirdCountdown ? 1.0 : 0.0,
                                  //   child: Countdown(
                                  //     controller: _dosedialogTimerController,
                                  //     seconds: duration_doseDialog,
                                  //     build:
                                  //         (BuildContext context, double time) {
                                  //       return Text(
                                  //         '${time.toStringAsFixed(1)}s',
                                  //         style: TextStyle(
                                  //           fontSize: GluclasAppThemeData
                                  //               .smallFontSize,
                                  //           color: GluclasAppThemeData
                                  //               .secondaryColor,
                                  //         ),
                                  //       );
                                  //     },
                                  //     interval:
                                  //         const Duration(milliseconds: 100),
                                  //     onFinished: () {
                                  //       //  _dialogTimerController.restart();
                                  //       //se non tocco niente

                                  //       if (!_doseDialogClosedManually) {
                                  //         Navigator.of(context).pop();
                                  //         _measurementDialogClosedManually =
                                  //             true;
                                  //         _doseDialogClosedManually = true;
                                  //       } else {
                                  //         _measurementDialogClosedManually =
                                  //             true;
                                  //         _doseDialogClosedManually = true;
                                  //       }
                                  //     },
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Column(
                        //   mainAxisAlignment: MainAxisAlignment.center,
                        //   children: [
                        //     const Row(
                        //         mainAxisAlignment: MainAxisAlignment.start,
                        //         children: [
                        //           Text("time:",
                        //               style: TextStyle(
                        //                   fontSize: GluclasAppThemeData
                        //                           .mediumFontSize +
                        //                       1)),
                        //         ]),
                        //     Row(
                        //       mainAxisAlignment: MainAxisAlignment.center,
                        //       children: [
                        //         Consumer<DatabaseRepository>(
                        //           builder: (context, dbr, child) {
                        //             return RichText(
                        //               text: TextSpan(
                        //                 children: [
                        //                   TextSpan(
                        //                     text:
                        //                         '$timeFromStart', // Variabile aggiornata dal timer
                        //                     style: TextStyle(
                        //                       fontSize:
                        //                           24, // Grandezza del numero
                        //                       fontWeight: FontWeight.bold,
                        //                       color: Colors.black,
                        //                     ),
                        //                   ),
                        //                   TextSpan(
                        //                     text: ' min', // La scritta "min"
                        //                     style: TextStyle(
                        //                       fontSize:
                        //                           18, // Grandezza diversa per "min"
                        //                       fontWeight: FontWeight.normal,
                        //                       color: Colors.black,
                        //                     ),
                        //                   ),
                        //                 ],
                        //               ),
                        //             );
                        //           },
                        //         )
                        //       ],
                        //     ),
                        //   ],
                        // ),
                      ],
                    )),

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
                              height: MediaQuery.of(context).size.height * 0.24,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartHyper(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.euglycemic ||
                              typeOfClamp == ExperimentStringsIt.euglycemic ||
                              typeOfClamp == ExperimentStringsDe.euglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.24,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartEu(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp ==
                                  ExperimentStringsEn.hypoglycemic ||
                              typeOfClamp == ExperimentStringsIt.hypoglycemic ||
                              typeOfClamp == ExperimentStringsDe.hypoglycemic) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.24,
                              color: GluclasAppThemeData.primaryColor,
                              child: BgChartHypo(dataPoints: dataPoints),
                            );
                          } else if (typeOfClamp == ExperimentStringsEn.isoIV ||
                              typeOfClamp == ExperimentStringsIt.isoIV ||
                              typeOfClamp == ExperimentStringsDe.isoIV) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.24,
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
                    height: screenHeight / 784 * 16,
                    color: GluclasAppThemeData.trasparentColor),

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
                              height: MediaQuery.of(context).size.height * 0.25,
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
                              height: MediaQuery.of(context).size.height * 0.25,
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
                              height: MediaQuery.of(context).size.height * 0.25,
                              color: GluclasAppThemeData.primaryColor,
                              child: GirChartHypo(
                                  dataPointsActual: dataPoints,
                                  dataPointsSuggested: dataPointsSuggested),
                            );
                          } else if (typeOfClamp == ExperimentStringsEn.isoIV ||
                              typeOfClamp == ExperimentStringsIt.isoIV ||
                              typeOfClamp == ExperimentStringsDe.isoIV) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.28,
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
                    height: screenHeight / 784 * 8,
                    color: GluclasAppThemeData.trasparentColor),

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
                                    LastSuggestedDosedb.toStringAsFixed(2);
                                double LastManualDosedb = data.manual_dose;
                                String LastManualDosedb_string =
                                    LastManualDosedb.toStringAsFixed(0);
                                DateTime LastDataTimedb = data.time_dose;
                                int minutesFromStart_dose =
                                    LastDataTimedb.difference(tStart).inMinutes;
                                String minuteFromStart_dose_string =
                                    minutesFromStart_dose.toString();

                                String hourandminutes_dose =
                                    "${LastDataTimedb.hour}:${LastDataTimedb.minute.toString().padLeft(2, '0')}";

                                bool selectedIsSuggested =
                                    data.selectedIsSuggested;

                                // bool doseAlreadyInserted =
                                //     prefs.getDoseAlreadyInserted();
                                bool doseAlreadyInserted =
                                    data.isDoseAlreadyInserted;
                                print(
                                    "doseAlreadyInserted: $doseAlreadyInserted");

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
                                                      '$LastMeasurementdb_string  ',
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
                                                                      .smallerFontSize -
                                                                  1),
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
                                                                            .smallerFontSize -
                                                                        1),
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
              ], //childdren della pageview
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
                            SizedBox(height: screenHeight / 784 * 10),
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
                                              .pzHeightwithHeight(pzheight)),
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
                                      ? ExperimentStringsEn.pzWeightwithWeight(
                                          pzweight)
                                      : isItalian
                                          ? ExperimentStringsIt
                                              .pzWeightwithWeight(pzweight)
                                          : ExperimentStringsDe
                                              .pzWeightwithWeight(pzweight)),
                            ),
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
              }),
            ],
          ),
        ));
  }

  /// THIS FUNCTION SHOWS THE DIALOG FOR THE SUGGESTED DOSE AND INSERTS THE VALUE IN THE DATABASE

  void showMeasurementDialog(BuildContext context) async {
    TextEditingController inrController = TextEditingController();
    TextEditingController timeController =
        TextEditingController(text: getCurrentTime());
    int timeFromStart = await getTimeFromStart(context);
    TextEditingController timeFromStartController =
        TextEditingController(text: timeFromStart.toString());
    // BuildContext dialogContext = context;
    // screen dimensions

    //

    showDialog(
      barrierColor: GluclasAppThemeData.barrierColor,
      context: navigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (BuildContext context) {
        String measurement = ''; // Variabile per memorizzare il valore inserito
        bool confirmClicked = false;
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);
        final isEnglish = languageProvider.currentLanguage == 'en';
        final isItalian = languageProvider.currentLanguage == 'it';
        final isGerman = languageProvider.currentLanguage == 'de';

        _measurementdialogTimerController.start(); //parte secondo timer
        _dosedialog = true;
        measurementInserted = false;
        return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    isEnglish
                        ? ExperimentStringsEn.insertNewBG
                        : isItalian
                            ? ExperimentStringsIt.insertNewBG
                            : ExperimentStringsDe.insertNewBG,
                    style: TextStyle(
                        fontSize: GluclasAppThemeData.smallerFontSize + 1)),
                InkWell(
                  child: const Icon(Icons.close),
                  onTap: () {
                    Navigator.of(context).pop();
                    _measurementDialogClosedManually = true;
                    _doseDialogClosedManually = true;
                    _measurementdialogTimerController.pause();
                  },
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEnglish
                                ? ExperimentStringsEn.insertBGValue
                                : isItalian
                                    ? ExperimentStringsIt.insertBGValue
                                    : ExperimentStringsDe.insertBGValue,
                          ),
                          TextField(
                            controller: inrController,
                            onChanged: (value) {
                              double? parsedValue = double.tryParse(value);
                              if (parsedValue == null) {
                                setState(() {
                                  measurement = '';
                                });
                              } else {
                                setState(() {
                                  measurement = value;
                                });
                              }
                            },
                            decoration: InputDecoration(
                              errorText: measurement.isEmpty
                                  ? isEnglish
                                      ? ExperimentStringsEn.insertValue
                                      : isItalian
                                          ? ExperimentStringsIt.insertValue
                                          : ExperimentStringsDe.insertValue
                                  : null,
                              errorStyle: TextStyle(
                                  color: GluclasAppThemeData
                                      .errorColor), // Colore del testo di errore
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: GluclasAppThemeData
                                        .errorColor), // Colore del bordo di errore
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isEnglish
                              ? ExperimentStringsEn.insertTime
                              : isItalian
                                  ? ExperimentStringsIt.insertTime
                                  : ExperimentStringsDe.insertTime),
                          // TextField(
                          //   controller: timeController,
                          //   decoration: InputDecoration(
                          //     border: OutlineInputBorder(),
                          //   ),
                          // ),

                          TextField(
                            controller: timeFromStartController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: <Widget>[
              Consumer<DatabaseRepository>(builder: (context, dbr, child) {
                var prefs = Provider.of<Preferences>(context, listen: false);
                int idexp = prefs.getIdExperiment();
                bool suggestionON = prefs.getSuggestionOn();
                return FutureBuilder(
                    future: fetchTstart(idexp),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        DateTime t_start = snapshot.data!;
                        // t_start = DateTime(t_start.year, t_start.month,
                        //     t_start.day, t_start.hour, t_start.minute);
                        List lista = returnRemainingTime(
                            t_start,
                            DateTime.now()
                                .add(const Duration(milliseconds: 1000)),
                            samplingTime);
                        //remainingSeconds = lista[0];

                        int tic_funzione = lista[1];

                        int ticGlobal = tic_funzione;
                        print("questo è t_start: $t_start");

                        //24    120
                        //AGGIUNGERE QUA
                        //ultimo ticGlobalin DB + tempopassato
                        return FutureBuilder(
                            future: dbr.findLastExperimentDataId(idexp),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                //se non è il primo dato
                                int idData = snapshot
                                    .data!; //conisdera l'ultimo inserito nel db e incrementa

                                bool doseAlreadyInserted =
                                    prefs.getDoseAlreadyInserted();

                                //Consumer<appProvider>(builder: (context, provider, child) {

                                return TextButton(
                                    child: Text(isEnglish
                                        ? ExperimentStringsEn.confirm
                                        : isItalian
                                            ? ExperimentStringsIt.confirm
                                            : ExperimentStringsDe.confirm),
                                    onPressed: () async {
                                      // Prendi l'ultimo idData associato a quel EXP e poi incrementa QUAQUA
                                      double? parsedValue =
                                          double.tryParse(measurement);

                                      // Controllo del valore di parsedValue
                                      if (parsedValue == null) {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn
                                                  .insertValueforBG
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .insertValueforBG
                                                  : ExperimentStringsDe
                                                      .insertValueforBG,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                        return; // Ferma l'esecuzione se parsedValue è nullo
                                      }

                                      // Controllo del range di parsedValue
                                      if (parsedValue < 20 / 18 ||
                                          parsedValue > 400 / 18) {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn.outOfRange
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .outOfRange
                                                  : ExperimentStringsDe
                                                      .outOfRange,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                        return; // Ferma l'esecuzione se parsedValue è fuori range
                                      }

                                      // Controllo dell'orario
                                      // final timeValue = timeController.text;
                                      print(
                                          "questo è timeFromStartController.text: ${timeFromStartController.text}");

                                      if (int.parse(timeFromStartController
                                                  .text) <
                                              -10 ||
                                          int.parse(timeFromStartController
                                                  .text) >
                                              300) {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn
                                                  .invalidTimeRange
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .invalidTimeRange
                                                  : ExperimentStringsDe
                                                      .invalidTimeRange,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                        return;
                                      }
                                      DateTime newMeasurementTime = t_start.add(
                                          Duration(
                                              minutes: int.parse(
                                                  timeFromStartController
                                                      .text)));

// Prendi ore e minuti direttamente dall'oggetto DateTime
                                      int hours = newMeasurementTime.hour;
                                      int minutes = newMeasurementTime.minute;

                                      print(
                                          "questo è Orario modificato: $hours:$minutes");

                                      if (newMeasurementTime
                                          .isAfter(DateTime.now())) {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn.future
                                              : isItalian
                                                  ? ExperimentStringsIt.future
                                                  : ExperimentStringsDe.future,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                        return;
                                      }

                                      if (hours < 0 ||
                                          hours > 23 ||
                                          minutes < 0 ||
                                          minutes > 59) {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn
                                                  .invalidTimeRange
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .invalidTimeRange
                                                  : ExperimentStringsDe
                                                      .invalidTimeRange,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                        return; // Ferma l'esecuzione se ore o minuti non sono validi
                                      }

                                      // Se tutti i controlli sono superati, procedi con l'inserimento dei dati
                                      doseAlreadyInserted = false;
                                      prefs.setDoseAlreadyInserted(
                                          doseAlreadyInserted);

                                      String timeText = timeController.text;
                                      DateTime currentDate = DateTime.now();

                                      idData++;
                                      _dosedialogTimerController
                                          .restart(); // Il timer per la dose riparte
                                      setState(() {
                                        confirmClicked = true;

                                        time_measurement = DateTime(
                                          currentDate.year,
                                          currentDate.month,
                                          currentDate.day,
                                          hours,
                                          minutes,
                                        );
                                      });

                                      time_measurement = newMeasurementTime;

                                      print(
                                          "questo è time_measurement: $time_measurement");

                                      // Controllo esistente misurazioni
                                      List<ExperimentData?>
                                          existingMeasurements = await dbr
                                              .findMeasurementByTicNotDeleted(
                                                  idexp, ticGlobal);
                                      List<double> existingMeasurement =
                                          existingMeasurements
                                              .map((e) => e!.measurements)
                                              .toList();

                                      double measurements =
                                          double.parse(measurement);

                                      // MODIFICA: METTI ticGlobal
                                      if (existingMeasurement.isEmpty &&
                                          measurements != '') {
                                        // Controllo che non ci siano già misure con quel tic
                                        Provider.of<DatabaseRepository>(context,
                                                listen: false)
                                            .insertExperimentData(
                                          ExperimentData(
                                              idData,
                                              measurements,
                                              time_measurement,
                                              idexp,
                                              ticGlobal,
                                              -0.1,
                                              0,
                                              true,
                                              time_measurement,
                                              0,
                                              false,
                                              false,
                                              false,
                                              DateTime(2023, 12, 2, 15, 30, 0),
                                              DateTime(2023, 12, 2, 15, 30, 0),
                                              1,
                                              true,
                                              false,
                                              ""),
                                        );

                                        prefs.saveLastMeasurement(measurements);
                                        prefs.saveLastMeasurementTime(
                                            time_measurement.toString());
                                        setState(() {
                                          dataPoints.add(FlSpot(
                                              ticGlobal.toDouble(),
                                              measurements));
                                        });

                                        // Naviga indietro e gestisci lo stato dei dialog
                                        Navigator.of(context).pop();
                                        _measurementDialogClosedManually = true;
                                        _doseDialogClosedManually = true;
                                        measurementInserted = true;
                                        _measurementdialogTimerController
                                            .pause();

                                        if (suggestionON) {
                                          showDoseDialog(context);
                                        }
                                      } else {
                                        Fluttertoast.showToast(
                                          msg: isEnglish
                                              ? ExperimentStringsEn.fiveMinutes
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .fiveMinutes
                                                  : ExperimentStringsDe
                                                      .fiveMinutes,
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 2,
                                          backgroundColor:
                                              GluclasAppThemeData.errorColor,
                                          textColor:
                                              GluclasAppThemeData.tertiaryColor,
                                          fontSize:
                                              GluclasAppThemeData.smallFontSize,
                                        );
                                      }
                                    });
                              } else {
                                return

                                    //Consumer<appProvider>(builder: (context, provider, child) {

                                    TextButton(
                                        child: Text(isEnglish
                                            ? ExperimentStringsEn.confirm
                                            : isItalian
                                                ? ExperimentStringsIt.confirm
                                                : ExperimentStringsDe.confirm),
                                        onPressed: () async {
                                          // Prendi l'ultimo idData associato a quel EXP e poi incrementa QUAQUA
                                          double? parsedValue =
                                              double.tryParse(measurement);

                                          // Controllo del valore di parsedValue
                                          if (parsedValue == null) {
                                            Fluttertoast.showToast(
                                              msg: isEnglish
                                                  ? ExperimentStringsEn
                                                      .insertValueforBG
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .insertValueforBG
                                                      : ExperimentStringsDe
                                                          .insertValueforBG,
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 1,
                                              backgroundColor:
                                                  GluclasAppThemeData
                                                      .errorColor,
                                              textColor: GluclasAppThemeData
                                                  .tertiaryColor,
                                              fontSize: GluclasAppThemeData
                                                  .smallFontSize,
                                            );
                                            return; // Ferma l'esecuzione se parsedValue è nullo
                                          }

                                          // Controllo del range di parsedValue
                                          if (parsedValue < 20 / 18 ||
                                              parsedValue > 400 / 18) {
                                            Fluttertoast.showToast(
                                              msg: isEnglish
                                                  ? ExperimentStringsEn
                                                      .outOfRange
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .outOfRange
                                                      : ExperimentStringsDe
                                                          .outOfRange,
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 1,
                                              backgroundColor:
                                                  GluclasAppThemeData
                                                      .errorColor,
                                              textColor: GluclasAppThemeData
                                                  .tertiaryColor,
                                              fontSize: GluclasAppThemeData
                                                  .smallFontSize,
                                            );
                                            return; // Ferma l'esecuzione se parsedValue è fuori range
                                          }

                                          if (int.parse(timeFromStartController
                                                      .text) <
                                                  -10 ||
                                              int.parse(timeFromStartController
                                                      .text) >
                                                  300) {
                                            Fluttertoast.showToast(
                                              msg: isEnglish
                                                  ? ExperimentStringsEn
                                                      .invalidTimeRange
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .invalidTimeRange
                                                      : ExperimentStringsDe
                                                          .invalidTimeRange,
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 1,
                                              backgroundColor:
                                                  GluclasAppThemeData
                                                      .errorColor,
                                              textColor: GluclasAppThemeData
                                                  .tertiaryColor,
                                              fontSize: GluclasAppThemeData
                                                  .smallFontSize,
                                            );
                                            return;
                                          }

                                          // Controllo dell'orario
                                          DateTime newMeasurementTime =
                                              t_start.add(Duration(
                                                  minutes: int.parse(
                                                      timeFromStartController
                                                          .text)));

                                          if (newMeasurementTime
                                              .isAfter(DateTime.now())) {
                                            Fluttertoast.showToast(
                                              msg: isEnglish
                                                  ? ExperimentStringsEn.future
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .future
                                                      : ExperimentStringsDe
                                                          .future,
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 1,
                                              backgroundColor:
                                                  GluclasAppThemeData
                                                      .errorColor,
                                              textColor: GluclasAppThemeData
                                                  .tertiaryColor,
                                              fontSize: GluclasAppThemeData
                                                  .smallFontSize,
                                            );
                                            return;
                                          }

// Prendi ore e minuti direttamente dall'oggetto DateTime
                                          int hours = newMeasurementTime.hour;
                                          int minutes =
                                              newMeasurementTime.minute;

                                          print(
                                              "Orario modificato: $hours:$minutes");

                                          String timeText = timeController.text;
                                          DateTime currentDate = DateTime.now();
                                          _idData++;

                                          _dosedialogTimerController
                                              .restart(); // Il timer per la dose riparte
                                          setState(() {
                                            confirmClicked = true;
                                            time_measurement = DateTime(
                                              currentDate.year,
                                              currentDate.month,
                                              currentDate.day,
                                              hours,
                                              minutes,
                                            );

                                            time_measurement =
                                                newMeasurementTime;
                                          });

                                          // Controllo esistente misurazioni
                                          List<ExperimentData?>
                                              existingMeasurements = await dbr
                                                  .findMeasurementByTicNotDeleted(
                                                      idexp, ticGlobal);
                                          List<double> existingMeasurement =
                                              existingMeasurements
                                                  .map((e) => e!.measurements)
                                                  .toList();

                                          double measurements =
                                              double.parse(measurement);

                                          // MODIFICA: METTI ticGlobal
                                          if (existingMeasurement.isEmpty &&
                                              measurements != '') {
                                            // Controllo che non ci siano già misure con quel tic
                                            Provider.of<DatabaseRepository>(
                                                    context,
                                                    listen: false)
                                                .insertExperimentData(
                                              ExperimentData(
                                                  _idData,
                                                  measurements,
                                                  time_measurement,
                                                  idexp,
                                                  ticGlobal,
                                                  -0.1,
                                                  0,
                                                  true,
                                                  time_measurement,
                                                  0,
                                                  false,
                                                  false,
                                                  false,
                                                  DateTime(
                                                      2023, 12, 2, 15, 30, 0),
                                                  DateTime(
                                                      2023, 12, 2, 15, 30, 0),
                                                  1,
                                                  true,
                                                  false,
                                                  ""),
                                            );

                                            prefs.saveLastMeasurement(
                                                measurements);
                                            prefs.saveLastMeasurementTime(
                                                time_measurement.toString());
                                            setState(() {
                                              dataPoints.add(FlSpot(
                                                  ticGlobal.toDouble(),
                                                  measurements));
                                            });

                                            // Naviga indietro e gestisci lo stato dei dialog
                                            Navigator.of(context).pop();
                                            _measurementDialogClosedManually =
                                                true;
                                            measurementInserted = true;
                                            _doseDialogClosedManually = true;
                                            _measurementdialogTimerController
                                                .pause();

                                            if (suggestionON) {
                                              showDoseDialog(context);
                                            }
                                          } else {
                                            Fluttertoast.showToast(
                                              msg: isEnglish
                                                  ? ExperimentStringsEn
                                                      .fiveMinutes
                                                  : isItalian
                                                      ? ExperimentStringsIt
                                                          .fiveMinutes
                                                      : ExperimentStringsDe
                                                          .fiveMinutes,
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 2,
                                              backgroundColor:
                                                  GluclasAppThemeData
                                                      .errorColor,
                                              textColor: GluclasAppThemeData
                                                  .tertiaryColor,
                                              fontSize: GluclasAppThemeData
                                                  .smallFontSize,
                                            );
                                          }
                                        });
                              }
                            });
                      } else {
                        return const CircularProgressIndicator();
                      }
                    });
              })
            ]);
      },
    );
  }

  String getCurrentTime() {
    DateTime now = DateTime.now();
    // DateTime nextHour = now.add(const Duration(hours: 1));
    DateTime nextHour = now;
    String formattedTime =
        '${nextHour.hour}:${nextHour.minute.toString().padLeft(2, '0')}';
    return formattedTime;
  }

  double truncateToTwoDecimalPlaces(double value) {
    return (value * 100).round() / 100;
  }

  /// THIS FUNCTION SHOWS THE DIALOG FOR THE SUGGESTED DOSE AND INSERTS THE VALUE IN THE DATABASE
  void showDoseDialog(BuildContext context) async {
    TextEditingController timedoseController =
        TextEditingController(text: getCurrentTime());
    int timeDoseFromStart = await getTimeFromStart(context);
    TextEditingController timeFromStartController =
        TextEditingController(text: timeDoseFromStart.toString());

    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();
    bool suggestionON = prefs.getSuggestionOn();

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

    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);

    var exp = await databaseRepository.findOneExperiment(idExp);
    var typeOfClamp = exp!.typeofclamp;

    print("questa è exp.ogtt_curve: ${exp.ogtt_curve}");

    // var lastExperimentData =
    //     await Provider.of<DatabaseRepository>(context, listen: false)
    //         .findLastExperimentDataByIdExpNotDeleted(idExp);

    /// NON SO PERCHE' QUESTE DUE RIGHE NON GLI PIACCIONO E OGNI TANTO NON PARTIVA IL DOSE DIALOG, CON LE DUE SOTTO QUINDI USANTO DATABASASEREPOSITORY.FIND ECC FUNZIONA BOH

    // var penultimateExperimentData =
    //     await Provider.of<DatabaseRepository>(context, listen: false)
    //         .getLastTwoLines(idExp);

    var lastExperimentData =
        await databaseRepository.findLastExperimentDataByIdExpNotDeleted(idExp);

    var penultimateExperimentData =
        await databaseRepository.getLastTwoLines(idExp);

    double lastMeasurement = lastExperimentData?.measurements ?? 0.0;
    double sumError = penultimateExperimentData.length > 1
        ? penultimateExperimentData[1]?.sum_error ?? 0.0
        : 0.0;

    double penultimateMeasurement = penultimateExperimentData.length > 1
        ? penultimateExperimentData[1]?.measurements ?? lastMeasurement
        : lastMeasurement;

    // Ottieni i tempi come DateTime
    DateTime lastTime = lastExperimentData?.time_measurement ?? DateTime.now();

    DateTime penultimateTime;
    if (penultimateExperimentData.length > 1) {
      // Se c'è una penultima misurazione, usala
      penultimateTime =
          penultimateExperimentData[1]?.time_measurement ?? lastTime;
    } else {
      // Se non c'è una penultima misurazione, imposta il penultimateTime come 5 secondi prima di lastTime
      penultimateTime = lastTime.subtract(Duration(minutes: 5));
    }

// Calcola la differenza di tempo in secondi
    double Ts = lastTime.difference(penultimateTime).inMinutes.toDouble();
    // double Ts = 5;

    await pidController.setParametersFromExperiment(databaseRepository, idExp);

    if (typeOfClamp == ExperimentStringsEn.isoIV ||
        typeOfClamp == ExperimentStringsIt.isoIV ||
        typeOfClamp == ExperimentStringsDe.isoIV) {
      List<double> referenceCurve =
          ExperimentInfo.convertStringToList(exp.ogtt_curve);
      print("reference curve: $referenceCurve");
      pidController.updateOgttCurve(referenceCurve);
    }

    ControlAction controlAction = pidController.calculate(
        lastMeasurement, penultimateMeasurement, sumError, Ts);

    _dosedialogTimerController.start(); //parte terzo timer
    double doseSuggested = -0.1;
    if (suggestionON == true) {
      doseSuggested = controlAction.action;
    }

    if (suggestionON == false) {
      controlAction.sumError = 0.0;
    }
    doseSuggested = truncateToTwoDecimalPlaces(doseSuggested);

    String doseSuggestedString = doseSuggested.toStringAsFixed(0);
    // Sostituisci con il valore da una lista
    double actualDose = -0.1; // Variabile per l'input utente
    _doseDialogClosedManually = false;
    doseInserted = false;
    TextEditingController actualDoseController =
        TextEditingController(text: doseSuggestedString);

    int ID = lastExperimentData!.ID;
    int ticGlobal = lastExperimentData.time_tic;

    databaseRepository.updateExperimentData(ExperimentData(
        ID,
        lastMeasurement,
        lastTime,
        idExp,
        ticGlobal,
        doseSuggested,
        actualDose,
        true, //la dose attuale è la suggerita
        time_dose,
        controlAction.sumError,
        true,
        false,
        false,
        DateTime(2023, 12, 2, 15, 30, 0),
        DateTime(2023, 12, 2, 15, 30, 0),
        1,
        true,
        false,
        ""));

    showDialog(
      barrierColor: GluclasAppThemeData.barrierColor,
      context: navigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (context) {
///////////////////// ALERT DIALOG PER LA DOSE /////////////

        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  isEnglish
                      ? ExperimentStringsEn.insertNewGIR
                      : isItalian
                          ? ExperimentStringsIt.insertNewGIR
                          : ExperimentStringsDe.insertNewGIR,
                  style:
                      TextStyle(fontSize: GluclasAppThemeData.smallFontSize)),
              InkWell(
                child: const Icon(Icons.close),
                onTap: () {
                  _dosedialogTimerController.pause();
                  Navigator.of(context).pop();
                  _doseDialogClosedManually = true;
                },
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                suggestionON
                    ? Row(
                        children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEnglish
                                      ? ExperimentStringsEn.suggestedGIR
                                      : isItalian
                                          ? ExperimentStringsIt.suggestedGIR
                                          : ExperimentStringsDe.suggestedGIR,
                                  style: TextStyle(
                                      fontSize:
                                          GluclasAppThemeData.smallerFontSize -
                                              1),
                                ),
                                // Text(
                                //   isEnglish
                                //       ? ExperimentStringsEn.glucoseInfusion
                                //       : ExperimentStringsIt.glucoseInfusion,
                                // ),
                              ]),
                          SizedBox(width: 15),
                          Text(
                            suggestionON
                                ? '$doseSuggestedString ml/h'
                                : isEnglish
                                    ? ExperimentStringsEn.suggestionOFF
                                    : isItalian
                                        ? ExperimentStringsIt.suggestionOFF
                                        : ExperimentStringsDe.suggestionOFF,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize:
                                    GluclasAppThemeData.smallFontSize + 2),
                          ),
                        ],
                      )
                    : Text(isEnglish
                        ? ExperimentStringsEn.suggestionOFF
                        : isItalian
                            ? ExperimentStringsIt.suggestionOFF
                            : ExperimentStringsDe.suggestionOFF),
                SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            isEnglish
                                ? ExperimentStringsEn.administredGIR
                                : isItalian
                                    ? ExperimentStringsIt.administredGIR
                                    : ExperimentStringsDe.administredGIR,
                            style: TextStyle(
                                fontSize: GluclasAppThemeData.smallerFontSize)),
                      ],
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: actualDoseController,
                        onChanged: (value) {
                          //  doseSuggested = double.parse('$doseSuggested');
                          actualDose = double.tryParse(value) ?? -0.1;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isEnglish
                              ? ExperimentStringsEn.insertTime
                              : isItalian
                                  ? ExperimentStringsIt.insertTime
                                  : ExperimentStringsDe.insertTime),
                          // TextField(
                          //   controller: timeController,
                          //   decoration: InputDecoration(
                          //     border: OutlineInputBorder(),
                          //   ),
                          // ),

                          TextField(
                            controller: timeFromStartController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        suggestionON
                            ? isEnglish
                                ? ExperimentStringsEn.confirmWithoutSpecifying
                                : isItalian
                                    ? ExperimentStringsIt
                                        .confirmWithoutSpecifying
                                    : ExperimentStringsDe
                                        .confirmWithoutSpecifying
                            : '',
                        style: TextStyle(
                          color: GluclasAppThemeData.lineColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            Consumer<DatabaseRepository>(builder: (context, dbr, child) {
              var prefs = Provider.of<Preferences>(context, listen: false);
              int idExp = prefs.getIdExperiment();
              return FutureBuilder(
                  future: fetchTstart(idExp),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      DateTime t_start = snapshot.data!;
                      // t_start = DateTime(t_start.year, t_start.month,
                      //     t_start.day, t_start.hour, t_start.minute);
                      List lista = returnRemainingTime(
                          t_start, DateTime.now(), samplingTime);
                      //samplingTime = lista[0];

                      int tic_funzione = lista[1];

                      int ticGlobal = tic_funzione;

                      return FutureBuilder(
                          future: dbr.findLastExperimentDataByIdExpNotDeleted(
                            idExp,
                          ), // anche qui e nella measurement forse da togliere proprio provider e iddato tanto basta prendere l'ultimo dato con idExp
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final data = snapshot.data;
                              int ID = data!.ID;
                              int IDExperiment = data.IDExperiment;
                              double INR_measurement = data.measurements;
                              DateTime INR_time = data.time_measurement;

                              bool doseAlreadyInserted =
                                  prefs.getDoseAlreadyInserted();

                              return TextButton(
                                onPressed: () {
                                  if (int.parse(timeFromStartController.text) <
                                          -10 ||
                                      int.parse(timeFromStartController.text) >
                                          300) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.invalidTimeRange
                                          : isItalian
                                              ? ExperimentStringsIt
                                                  .invalidTimeRange
                                              : ExperimentStringsDe
                                                  .invalidTimeRange,
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor:
                                          GluclasAppThemeData.tertiaryColor,
                                      fontSize:
                                          GluclasAppThemeData.smallFontSize,
                                    );
                                    return;
                                  }

                                  DateTime newDoseTime = t_start.add(Duration(
                                      minutes: int.parse(
                                          timeFromStartController.text)));

                                  if (newDoseTime.isAfter(DateTime.now())) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.future
                                          : isItalian
                                              ? ExperimentStringsIt.future
                                              : ExperimentStringsDe.future,
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor:
                                          GluclasAppThemeData.tertiaryColor,
                                      fontSize:
                                          GluclasAppThemeData.smallFontSize,
                                    );
                                    return;
                                  }

// Prendi ore e minuti direttamente dall'oggetto DateTime
                                  int hoursDose = newDoseTime.hour;
                                  int minutesDose = newDoseTime.minute;

                                  // Costruire un oggetto DateTime con la data corrente e l'ora e i minuti inseriti
                                  DateTime currentDate = DateTime.now();
                                  setState(() {
                                    time_dose = DateTime(
                                      currentDate.year,
                                      currentDate.month,
                                      currentDate.day,
                                      hoursDose,
                                      minutesDose,
                                    );

                                    time_dose = newDoseTime;
                                  });

                                  // Controllo su actualDose
                                  if (actualDose < 0 && actualDose != -0.1) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.insertValidGIR
                                          : isItalian
                                              ? ExperimentStringsIt
                                                  .insertValidGIR
                                              : ExperimentStringsDe
                                                  .insertValidGIR,
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: ToastGravity.BOTTOM,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                    doseInserted = false;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    doseAlreadyInserted = false;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    _doseInserted = false;
                                    _doseDialogClosedManually = false;

                                    print("actualDose: $actualDose");
                                    return; // Ferma l'esecuzione se actualDose è minore di zero
                                  }

                                  //se non c'è il sugerrimento del PID setto la suggerita a negativa
                                  if (actualDose < 0 && doseSuggested >= 0) {
                                    //vuol dire che non ho toccato il campo manuale e quindi la dose usata è la SUGGERITA
                                    //
                                    actualDose = doseSuggested;

                                    Provider.of<DatabaseRepository>(context,
                                            listen: false)
                                        .updateExperimentData(ExperimentData(
                                            ID,
                                            INR_measurement,
                                            INR_time,
                                            IDExperiment,
                                            ticGlobal,
                                            doseSuggested,
                                            actualDose,
                                            true, //la dose attuale è la suggerita
                                            time_dose,
                                            controlAction.sumError,
                                            true,
                                            false,
                                            false,
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            1,
                                            true,
                                            false,
                                            ""));
                                    doseInserted = true;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    prefs.saveLastDose(actualDose);
                                    prefs
                                        .saveLastDoseTime(time_dose.toString());
                                    _dosedialogTimerController.pause();
                                    // Qui puoi fare qualcosa con actualDose
                                    doseAlreadyInserted = true;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    Navigator.of(context).pop();
                                    _doseDialogClosedManually = true;
                                    _doseInserted = true;
                                  }
                                  if ((actualDose >= 0 &&
                                          doseSuggested >= 0 &&
                                          actualDose != doseSuggested) ||
                                      (actualDose >= 0 &&
                                          doseSuggested < 0 &&
                                          actualDose != doseSuggested)) {
                                    Provider.of<DatabaseRepository>(context,
                                            listen: false)
                                        .updateExperimentData(ExperimentData(
                                            ID,
                                            INR_measurement,
                                            INR_time,
                                            IDExperiment,
                                            ticGlobal,
                                            doseSuggested,
                                            actualDose,
                                            false, //SSCRIVI UN IF
                                            time_dose,
                                            controlAction.sumError,
                                            true,
                                            false,
                                            false,
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            1,
                                            true,
                                            false,
                                            ""));
                                    doseInserted = true;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    prefs.saveLastDose(actualDose);
                                    prefs
                                        .saveLastDoseTime(time_dose.toString());
                                    _dosedialogTimerController.pause();
                                    // Qui puoi fare qualcosa con actualDose
                                    doseAlreadyInserted = true;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    Navigator.of(context).pop();
                                    _doseDialogClosedManually = true;
                                    _doseInserted = true;
                                  }
                                  if (actualDose < 0 && doseSuggested < 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isEnglish
                                              ? ExperimentStringsEn
                                                  .insertValidGIR
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .insertValidGIR
                                                  : ExperimentStringsDe
                                                      .insertValidGIR,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        duration: const Duration(seconds: 5),
                                        backgroundColor:
                                            GluclasAppThemeData.errorColor,
                                      ),
                                    );
                                    doseInserted = false;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);

                                    doseAlreadyInserted = false;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    _doseInserted = false;
                                    _doseDialogClosedManually = false;
                                  }
                                },
                                child: Text(isEnglish
                                    ? ExperimentStringsEn.confirm
                                    : isItalian
                                        ? ExperimentStringsIt.confirm
                                        : ExperimentStringsDe.confirm),
                              );
                            } else {
                              return const CircularProgressIndicator();
                            }
                          });
                    } else {
                      return const CircularProgressIndicator();
                    }
                  });
            })
          ],
        );
      },
    );
  }

  /// THIS FUNCTION SHOWS THE DIALOG FOR THE SUGGESTED DOSE AND INSERTS THE VALUE IN THE DATABASE
  void showDoseDialogWithoutBG(BuildContext context) async {
    TextEditingController timedoseController =
        TextEditingController(text: getCurrentTime());
    int timeDoseFromStart = await getTimeFromStart(context);
    TextEditingController timeFromStartController =
        TextEditingController(text: timeDoseFromStart.toString());

    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();
    bool suggestionON = prefs.getSuggestionOn();

    // screen dimensions

    //

    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);

    var exp = await databaseRepository.findOneExperiment(idExp);
    var typeOfClamp = exp!.typeofclamp;
    DateTime t_start = exp.tStart;

    var lastExperimentData =
        await databaseRepository.findLastExperimentDataByIdExpNotDeleted(idExp);
    int ID;

    if (lastExperimentData == null) {
      ID = 0;
    } else {
      ID = lastExperimentData!.ID;
    }

    double sumError;
    if (lastExperimentData == null) {
      sumError = 0.0;
    } else {
      sumError = lastExperimentData.sum_error;
    }

    double Ts =
        5; // metto di default 5 quando non so quando sarà la prossima misura

    List lista = returnRemainingTime(t_start, DateTime.now(), samplingTime);
    int ticGlobal = lista[1];

    databaseRepository.insertExperimentData(
      ExperimentData(
          ID + 1,
          -1,
          DateTime.now(),
          idExp,
          ticGlobal,
          -0.1,
          0,
          true,
          DateTime.now(),
          sumError,
          false,
          false,
          false,
          DateTime(2023, 12, 2, 15, 30, 0),
          DateTime(2023, 12, 2, 15, 30, 0),
          1,
          false,
          false //non so se serve
          ,
          ""),
    );

    await pidController.setParametersFromExperiment(databaseRepository, idExp);

    if (typeOfClamp == ExperimentStringsEn.isoIV ||
        typeOfClamp == ExperimentStringsIt.isoIV ||
        typeOfClamp == ExperimentStringsDe.isoIV) {
      List<double> referenceCurve =
          ExperimentInfo.convertStringToList(exp.ogtt_curve);
      print("reference curve: $referenceCurve");
      pidController.updateOgttCurve(referenceCurve);
    }

    ControlAction controlAction =
        pidController.calculateWithoutBG(Ts, sumError);

    _dosedialogTimerController.start(); //parte terzo timer
    double doseSuggested = -0.1;
    if (suggestionON == true) {
      doseSuggested = controlAction.action;
      if (doseSuggested < 0) {
        doseSuggested = 0;
      }
    }

    if (suggestionON == false) {
      controlAction.sumError = 0.0;
    }
    doseSuggested = truncateToTwoDecimalPlaces(doseSuggested);

    String doseSuggestedString = doseSuggested.toStringAsFixed(0);
    // Sostituisci con il valore da una lista
    double actualDose = -0.1; // Variabile per l'input utente
    _doseDialogClosedManually = false;
    doseInserted = false;
    TextEditingController actualDoseController =
        TextEditingController(text: doseSuggestedString);

    databaseRepository.updateExperimentData(
      ExperimentData(
          ID + 1,
          -1,
          DateTime.now(),
          idExp,
          ticGlobal,
          doseSuggested,
          0,
          true,
          DateTime.now(),
          sumError,
          false,
          false,
          false,
          DateTime(2023, 12, 2, 15, 30, 0),
          DateTime(2023, 12, 2, 15, 30, 0),
          1,
          false,
          false,
          ""),
    );

    showDialog(
      barrierColor: GluclasAppThemeData.barrierColor,
      context: navigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (context) {
///////////////////// ALERT DIALOG PER LA DOSE /////////////

        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  isEnglish
                      ? ExperimentStringsEn.insertNewGIR
                      : isItalian
                          ? ExperimentStringsIt.insertNewGIR
                          : ExperimentStringsDe.insertNewGIR,
                  style:
                      TextStyle(fontSize: GluclasAppThemeData.smallFontSize)),
              InkWell(
                child: const Icon(Icons.close),
                onTap: () {
                  _dosedialogTimerController.pause();
                  Navigator.of(context).pop();
                  _doseDialogClosedManually = true;
                },
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                suggestionON
                    ? Row(
                        children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEnglish
                                      ? ExperimentStringsEn.suggestedGIR
                                      : isItalian
                                          ? ExperimentStringsIt.suggestedGIR
                                          : ExperimentStringsDe.suggestedGIR,
                                  style: TextStyle(
                                      fontSize:
                                          GluclasAppThemeData.smallerFontSize -
                                              1),
                                ),
                                // Text(
                                //   isEnglish
                                //       ? ExperimentStringsEn.glucoseInfusion
                                //       : ExperimentStringsIt.glucoseInfusion,
                                // ),
                              ]),
                          SizedBox(width: 15),
                          Text(
                            suggestionON
                                ? '$doseSuggestedString ml/h'
                                : isEnglish
                                    ? ExperimentStringsEn.suggestionOFF
                                    : isItalian
                                        ? ExperimentStringsIt.suggestionOFF
                                        : ExperimentStringsDe.suggestionOFF,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize:
                                    GluclasAppThemeData.smallFontSize + 2),
                          ),
                        ],
                      )
                    : Text(isEnglish
                        ? ExperimentStringsEn.suggestionOFF
                        : isItalian
                            ? ExperimentStringsIt.suggestionOFF
                            : ExperimentStringsDe.suggestionOFF),
                SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            isEnglish
                                ? ExperimentStringsEn.administredGIR
                                : isItalian
                                    ? ExperimentStringsIt.administredGIR
                                    : ExperimentStringsDe.administredGIR,
                            style: TextStyle(
                                fontSize: GluclasAppThemeData.smallerFontSize)),
                      ],
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: actualDoseController,
                        onChanged: (value) {
                          //  doseSuggested = double.parse('$doseSuggested');
                          actualDose = double.tryParse(value) ?? -0.1;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isEnglish
                              ? ExperimentStringsEn.insertTime
                              : isItalian
                                  ? ExperimentStringsIt.insertTime
                                  : ExperimentStringsDe.insertTime),
                          // TextField(
                          //   controller: timeController,
                          //   decoration: InputDecoration(
                          //     border: OutlineInputBorder(),
                          //   ),
                          // ),

                          TextField(
                            controller: timeFromStartController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        suggestionON
                            ? isEnglish
                                ? ExperimentStringsEn.confirmWithoutSpecifying
                                : isItalian
                                    ? ExperimentStringsIt
                                        .confirmWithoutSpecifying
                                    : ExperimentStringsDe
                                        .confirmWithoutSpecifying
                            : '',
                        style: TextStyle(
                          color: GluclasAppThemeData.lineColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            Consumer<DatabaseRepository>(builder: (context, dbr, child) {
              var prefs = Provider.of<Preferences>(context, listen: false);
              int idExp = prefs.getIdExperiment();
              return FutureBuilder(
                  future: fetchTstart(idExp),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      DateTime t_start = snapshot.data!;
                      // t_start = DateTime(t_start.year, t_start.month,
                      //     t_start.day, t_start.hour, t_start.minute);
                      List lista = returnRemainingTime(
                          t_start, DateTime.now(), samplingTime);
                      //samplingTime = lista[0];

                      int tic_funzione = lista[1];

                      int ticGlobal = tic_funzione;

                      return FutureBuilder(
                          future: dbr.findLastExperimentDataByIdExpNotDeleted(
                            idExp,
                          ), // anche qui e nella measurement forse da togliere proprio provider e iddato tanto basta prendere l'ultimo dato con idExp
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final data = snapshot.data;
                              int ID = data!.ID;
                              int IDExperiment = data.IDExperiment;
                              double INR_measurement = data.measurements;
                              DateTime INR_time = data.time_measurement;

                              bool doseAlreadyInserted =
                                  prefs.getDoseAlreadyInserted();

                              return TextButton(
                                onPressed: () {
                                  if (int.parse(timeFromStartController.text) <
                                          -10 ||
                                      int.parse(timeFromStartController.text) >
                                          300) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.invalidTimeRange
                                          : isItalian
                                              ? ExperimentStringsIt
                                                  .invalidTimeRange
                                              : ExperimentStringsDe
                                                  .invalidTimeRange,
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor:
                                          GluclasAppThemeData.tertiaryColor,
                                      fontSize:
                                          GluclasAppThemeData.smallFontSize,
                                    );
                                    return;
                                  }

                                  DateTime newDoseTime = t_start.add(Duration(
                                      minutes: int.parse(
                                          timeFromStartController.text)));

                                  if (newDoseTime.isAfter(DateTime.now())) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.future
                                          : isItalian
                                              ? ExperimentStringsIt.future
                                              : ExperimentStringsDe.future,
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor:
                                          GluclasAppThemeData.tertiaryColor,
                                      fontSize:
                                          GluclasAppThemeData.smallFontSize,
                                    );
                                    return;
                                  }

// Prendi ore e minuti direttamente dall'oggetto DateTime
                                  int hoursDose = newDoseTime.hour;
                                  int minutesDose = newDoseTime.minute;

                                  // Costruire un oggetto DateTime con la data corrente e l'ora e i minuti inseriti
                                  DateTime currentDate = DateTime.now();
                                  setState(() {
                                    time_dose = DateTime(
                                      currentDate.year,
                                      currentDate.month,
                                      currentDate.day,
                                      hoursDose,
                                      minutesDose,
                                    );

                                    time_dose = newDoseTime;
                                  });

                                  // Controllo su actualDose
                                  if (actualDose < 0 && actualDose != -0.1) {
                                    Fluttertoast.showToast(
                                      msg: isEnglish
                                          ? ExperimentStringsEn.insertValidGIR
                                          : isItalian
                                              ? ExperimentStringsIt
                                                  .insertValidGIR
                                              : ExperimentStringsDe
                                                  .insertValidGIR,
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: ToastGravity.BOTTOM,
                                      backgroundColor:
                                          GluclasAppThemeData.errorColor,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                    doseInserted = false;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    doseAlreadyInserted = false;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    _doseInserted = false;
                                    _doseDialogClosedManually = false;

                                    print("actualDose: $actualDose");
                                    return; // Ferma l'esecuzione se actualDose è minore di zero
                                  }

                                  //se non c'è il sugerrimento del PID setto la suggerita a negativa
                                  if (actualDose < 0 && doseSuggested >= 0) {
                                    //vuol dire che non ho toccato il campo manuale e quindi la dose usata è la SUGGERITA
                                    //
                                    actualDose = doseSuggested;

                                    Provider.of<DatabaseRepository>(context,
                                            listen: false)
                                        .updateExperimentData(ExperimentData(
                                            ID,
                                            INR_measurement,
                                            time_dose,
                                            IDExperiment,
                                            ticGlobal,
                                            doseSuggested,
                                            actualDose,
                                            true, //la dose attuale è la suggerita
                                            time_dose,
                                            controlAction.sumError,
                                            true,
                                            false,
                                            false,
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            1,
                                            false,
                                            false,
                                            ""));
                                    doseInserted = true;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    prefs.saveLastDose(actualDose);
                                    prefs
                                        .saveLastDoseTime(time_dose.toString());
                                    _dosedialogTimerController.pause();
                                    // Qui puoi fare qualcosa con actualDose
                                    doseAlreadyInserted = true;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    Navigator.of(context).pop();
                                    _doseDialogClosedManually = true;
                                    _doseInserted = true;
                                  }
                                  if ((actualDose >= 0 &&
                                          doseSuggested >= 0 &&
                                          actualDose != doseSuggested) ||
                                      (actualDose >= 0 &&
                                          doseSuggested < 0 &&
                                          actualDose != doseSuggested)) {
                                    Provider.of<DatabaseRepository>(context,
                                            listen: false)
                                        .updateExperimentData(ExperimentData(
                                            ID,
                                            INR_measurement,
                                            INR_time,
                                            IDExperiment,
                                            ticGlobal,
                                            doseSuggested,
                                            actualDose,
                                            false, //SSCRIVI UN IF
                                            time_dose,
                                            controlAction.sumError,
                                            true,
                                            false,
                                            false,
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            DateTime(2023, 12, 2, 15, 30, 0),
                                            1,
                                            false,
                                            false,
                                            ""));
                                    doseInserted = true;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);
                                    prefs.saveLastDose(actualDose);
                                    prefs
                                        .saveLastDoseTime(time_dose.toString());
                                    _dosedialogTimerController.pause();
                                    // Qui puoi fare qualcosa con actualDose
                                    doseAlreadyInserted = true;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    Navigator.of(context).pop();
                                    _doseDialogClosedManually = true;
                                    _doseInserted = true;
                                  }
                                  if (actualDose < 0 && doseSuggested < 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isEnglish
                                              ? ExperimentStringsEn
                                                  .insertValidGIR
                                              : isItalian
                                                  ? ExperimentStringsIt
                                                      .insertValidGIR
                                                  : ExperimentStringsDe
                                                      .insertValidGIR,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        duration: const Duration(seconds: 5),
                                        backgroundColor:
                                            GluclasAppThemeData.errorColor,
                                      ),
                                    );
                                    doseInserted = false;
                                    var prefs = Provider.of<Preferences>(
                                        context,
                                        listen: false);

                                    doseAlreadyInserted = false;
                                    prefs.setDoseAlreadyInserted(
                                        doseAlreadyInserted);
                                    _doseInserted = false;
                                    _doseDialogClosedManually = false;
                                  }
                                },
                                child: Text(isEnglish
                                    ? ExperimentStringsEn.confirm
                                    : isItalian
                                        ? ExperimentStringsIt.confirm
                                        : ExperimentStringsDe.confirm),
                              );
                            } else {
                              return const CircularProgressIndicator();
                            }
                          });
                    } else {
                      return const CircularProgressIndicator();
                    }
                  });
            })
          ],
        );
      },
    );
  }

  void showConfirmationDialogWithoutBG(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Action'),
          content: Text('Are you sure you want to proceed without BG?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context)
                    .pop(); // Chiudi il dialogo senza fare nulla
              },
            ),
            TextButton(
              child: Text('Proceed'),
              onPressed: () async {
                var prefs = Provider.of<Preferences>(context, listen: false);
                int idexp = prefs.getIdExperiment();

                var databaseRepository =
                    Provider.of<DatabaseRepository>(context, listen: false);
                var exp = await databaseRepository.findOneExperiment(idexp);
                DateTime t_start = exp!.tStart;

                List lista =
                    returnRemainingTime(t_start, DateTime.now(), samplingTime);

                int ticGlobal = lista[1];

                List<ExperimentData?> existingMeasurements =
                    await databaseRepository.findMeasurementByTicNotDeleted(
                        idexp, ticGlobal);
                List<double> existingMeasurement =
                    existingMeasurements.map((e) => e!.measurements).toList();

                if (existingMeasurement.isNotEmpty) {
                  Fluttertoast.showToast(
                    msg: 'Error: Infusion already inserted',
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: GluclasAppThemeData.errorColor,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                  return;
                }

                Navigator.of(context).pop(); // Chiudi il dialogo

                // Ora esegui l'inserimento senza BG
                showDoseDialogWithoutBG(context);
              },
            ),
          ],
        );
      },
    );
  }

  /// THIS FUNCTION RETURNS THE REMAINING TIME TO THE NEXT "TIC" (THE END OF THE TIMER) AND THE GLOBAL TIC FROM THE BEGINNING OF THE EXPERIMENT. IT UTILIZES THE TIME OF THE BEGINNING OF THE EXPERIMENT AND THE CURRENT TIME.
  List<int> returnRemainingTime(
      DateTime tStart, DateTime t_riapertura, int samplingTime) {
    int differenza_secondi = t_riapertura.difference(tStart).inSeconds;
    int prossimo_tic =
        (differenza_secondi / samplingTime).ceil() * samplingTime;
    int secondi_mancanti = prossimo_tic - differenza_secondi;
    double ticGlobalFromTheBeginningDouble =
        ((prossimo_tic / samplingTime) - 1) *
            5; // per il debug, nella realtà è la riga sotto
    // double ticGlobalFromTheBeginningDouble =  ((prossimo_tic / samplingTime) - 1) * ( samplingTime / 60 );
    int ticGlobalFromTheBeginning = ticGlobalFromTheBeginningDouble.toInt();
    return [secondi_mancanti, ticGlobalFromTheBeginning];
  }

  void _showExperimentDataDialog(BuildContext context, int idExperiment) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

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
            FloatingActionButton(
              backgroundColor: Color.fromARGB(255, 0, 0, 0),
              onPressed: () {
                setState(() {});
              },
              elevation: 6,
              child: DropdownButtonHideUnderline(
                child: PopupMenuButton<String>(
                  icon: Container(
                    decoration: BoxDecoration(
                      color: GluclasAppThemeData.textColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      size: screenHeight / 784 * 30.0,
                      color: GluclasAppThemeData.tertiaryColor,
                    ),
                  ),
                  itemBuilder: (BuildContext context) {
                    return [
                      // "Add old BG",
                      // "Add old GIR",
                      "Add note",
                    ].map((String choice) {
                      return PopupMenuItem<String>(
                        value: choice,
                        child: Text(choice),
                      );
                    }).toList();
                  },
                  onSelected: (String choice) {
                    if (choice == "Add old BG") {}
                    if (choice == "Add note") {
                      showNoteDialog(context);
                    }
                  },
                  offset: Offset(0, -screenHeight / 784 * 120),
                ),
              ),
            ),
            SizedBox(width: 25),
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

    List lista = returnRemainingTime(tStart, DateTime.now(), samplingTime);
    int currentTic = lista[1];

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
            label:
                Text("Modify", style: TextStyle(fontWeight: FontWeight.bold)),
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
                experimentData.suggested_dose == -0.1
                    ? isEnglish
                        ? ExperimentStringsEn.suggestionOFF
                        : isItalian
                            ? ExperimentStringsIt.suggestionOFF
                            : ExperimentStringsDe.suggestionOFF
                    : experimentData.suggested_dose.toStringAsFixed(0),
                style: TextStyle(color: Colors.blueGrey),
              )),
              DataCell(IconButton(
                icon: Icon(dataTic == currentTic ? Icons.delete : Icons.edit,
                    color: Colors.blue),
                onPressed: () {
                  if (dataTic == currentTic) {
                    _showDeleteDataDialog(context, experimentData);
                    setState(() {
                      filteredData.remove(experimentData);
                    });
                  } else {
                    _showModifyDialog(context, experimentData, experimentInfo);
                  }
                },
              )),
              DataCell(
                experimentData.note.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.note, color: Colors.blue),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text("Note"),
                                content: Text(experimentData.note),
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
                      )
                    : SizedBox.shrink(),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showDeleteDataDialog(
      BuildContext context, ExperimentData experimentData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        int IDdata = experimentData.ID;
        int IDexp = experimentData.IDExperiment;
        return AlertDialog(
          title: Text("Delete Data $IDdata"),
          content: Text(
            "Are you sure you want to delete this data? This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context)
                    .pop(); // Chiudi il dialogo senza cancellare
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                await Provider.of<DatabaseRepository>(context, listen: false)
                    .updateExperimentData(ExperimentData(
                        experimentData.ID,
                        experimentData.measurements,
                        experimentData.time_measurement,
                        experimentData.IDExperiment,
                        experimentData.time_tic,
                        experimentData.suggested_dose,
                        experimentData.manual_dose,
                        experimentData.selectedIsSuggested,
                        experimentData.time_dose,
                        experimentData.sum_error,
                        experimentData.isDoseAlreadyInserted,
                        experimentData.isModifiedBG,
                        experimentData.isModifiedGIR,
                        experimentData.modificationTime,
                        DateTime.now(),
                        experimentData.version,
                        experimentData.isBGinserted,
                        true,
                        ""));

                // // Logica per eliminare il dato dal database
                // await Provider.of<DatabaseRepository>(context, listen: false)
                //     .deleteSingleExperimentData(IDexp,
                //         IDdata); // Presumo esista questa funzione nel repository

                doseInserted = false;
                setState(() {});
                // Chiudi il dialogo dopo l'eliminazione
                Navigator.of(context).pop();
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

  void _showModifyDialog(BuildContext context, ExperimentData experimentData,
      ExperimentInfo experimentInfo) {
    DateTime tStart = experimentInfo.tStart;
    int minutesFromStartBG =
        experimentData.time_measurement.difference(tStart).inMinutes;
    int minutesFromStartGIR =
        experimentData.time_dose.difference(tStart).inMinutes;

    final TextEditingController bgTimeController =
        TextEditingController(text: minutesFromStartBG.toString());
    final TextEditingController bgController =
        TextEditingController(text: experimentData.measurements.toString());
    final TextEditingController girTimeController =
        TextEditingController(text: minutesFromStartGIR.toString());
    final TextEditingController administeredGIRController =
        TextEditingController(text: experimentData.manual_dose.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        int IDdata = experimentData.ID;
        return AlertDialog(
          title: Text("Modify Data $IDdata"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: bgTimeController,
                  decoration: InputDecoration(labelText: "BG Time (min)"),
                  keyboardType: TextInputType.number,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
                TextField(
                  controller: bgController,
                  decoration: InputDecoration(labelText: "BG (mmol/l)"),
                  keyboardType: TextInputType.number,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
                TextField(
                  controller: girTimeController,
                  decoration: InputDecoration(labelText: "GIR Time (min)"),
                  keyboardType: TextInputType.number,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
                TextField(
                  controller: administeredGIRController,
                  decoration:
                      InputDecoration(labelText: "Administered GIR (ml/h)"),
                  keyboardType: TextInputType.number,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                int idData = experimentData.ID;
                int IdExp = experimentData.IDExperiment;
                int version = experimentData.version;
                double suggested_dose = experimentData.suggested_dose;
                double sum_error = experimentData.sum_error;
                bool isDoseAlreadyInserted =
                    experimentData.isDoseAlreadyInserted;

                // Aggiorna i dati con i valori modificati
                double newMeasurements = double.parse(bgController.text);
                DateTime newTimeMeasurement = tStart
                    .add(Duration(minutes: int.parse(bgTimeController.text)));
                DateTime newTimeDose = tStart
                    .add(Duration(minutes: int.parse(girTimeController.text)));
                double newManualDose =
                    double.parse(administeredGIRController.text);

                // Confronto per sapere se sono stati modificati BG o GIR
                bool isModifiedBG =
                    newMeasurements != experimentData.measurements ||
                        newTimeMeasurement != experimentData.time_measurement;

                bool isModifiedGIR =
                    newManualDose != experimentData.manual_dose ||
                        newTimeDose != experimentData.time_dose;

                DateTime modificationTime = DateTime.now();

                List lista = returnRemainingTime(
                    tStart, newTimeMeasurement, samplingTime);
                int ticGlobal = lista[1];
                bool isBGinserted = experimentData.isBGinserted;

                // Aggiorna il database
                await Provider.of<DatabaseRepository>(context, listen: false)
                    .insertExperimentData(
                  ExperimentData(
                      idData,
                      newMeasurements,
                      newTimeMeasurement,
                      IdExp,
                      ticGlobal,
                      suggested_dose,
                      newManualDose,
                      true, // Presumo che stai selezionando manualmente questa dose
                      newTimeDose,
                      sum_error,
                      isDoseAlreadyInserted,
                      isModifiedBG, // Passa il valore corretto
                      isModifiedGIR, // Passa il valore corretto
                      modificationTime,
                      DateTime(2023, 12, 2, 15, 30, 0),
                      version + 1,
                      isBGinserted,
                      false,
                      ""),
                );

                // Chiudi il dialogo e aggiorna la tabella
                Navigator.of(context).pop();
              },
              child: Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  void showNoteDialog(BuildContext context) async {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();

    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);
    var exp = await databaseRepository.findOneExperiment(idExp);
    DateTime tStart = exp!.tStart;

    int minutesFromStartNote = await getTimeFromStart(context);

    final TextEditingController noteTimeController =
        TextEditingController(text: minutesFromStartNote.toString());
    final TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Add Note"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(labelText: "Note"),
                  keyboardType: TextInputType.text,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
                TextField(
                  controller: noteTimeController,
                  decoration:
                      InputDecoration(labelText: "Note Time (min from start)"),
                  keyboardType: TextInputType.number,
                  scrollPadding: EdgeInsets.all(20.0),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                String note = noteController.text;
                DateTime noteTime = tStart
                    .add(Duration(minutes: int.parse(noteTimeController.text)));
                print("questo è tstart: $tStart");
                print("questo è noteTime: $noteTime");
                List lista = returnRemainingTime(
                    tStart, noteTime.add(Duration(seconds: 1)), samplingTime);
                int ticNote = lista[1];
                print("questo è ticNote: $ticNote");

                List<ExperimentData?> experimentData = await databaseRepository
                    .findMeasurementByTicNotDeleted(idExp, ticNote);

                // print(
                //     "Questo è tic experimentData: ${experimentData[0]!.time_tic}");

                if (experimentData.isNotEmpty) {
                  if (experimentData.length == 1) {
                    await Provider.of<DatabaseRepository>(context,
                            listen: false)
                        .updateExperimentData(ExperimentData(
                            experimentData[0]!.ID,
                            experimentData[0]!.measurements,
                            experimentData[0]!.time_measurement,
                            experimentData[0]!.IDExperiment,
                            experimentData[0]!.time_tic,
                            experimentData[0]!.suggested_dose,
                            experimentData[0]!.manual_dose,
                            experimentData[0]!.selectedIsSuggested,
                            experimentData[0]!.time_dose,
                            experimentData[0]!.sum_error,
                            experimentData[0]!.isDoseAlreadyInserted,
                            experimentData[0]!.isModifiedBG,
                            experimentData[0]!.isModifiedGIR,
                            experimentData[0]!.modificationTime,
                            experimentData[0]!.deletionTime,
                            experimentData[0]!.version,
                            experimentData[0]!.isBGinserted,
                            experimentData[0]!.isDeleted,
                            note));
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Error: more than one data with the same TIC',
                      toastLength: Toast.LENGTH_LONG,
                      gravity: ToastGravity.BOTTOM,
                      backgroundColor: GluclasAppThemeData.errorColor,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                    return;
                  }
                } else {
                  Fluttertoast.showToast(
                    msg: 'Error: No data with this tic',
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: GluclasAppThemeData.errorColor,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                  return;
                }

                // Chiudi il dialogo
                Navigator.of(context).pop();
              },
              child: Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

// Funzione per caricare il file CSV su Drive
  Future<void> uploadFileToDrive(File file) async {
    try {
      // Fai il sign-in dell'utente per ottenere le credenziali
      GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('User canceled the sign-in');
        return;
      }

      // Ottieni le credenziali di autenticazione
      GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final authHeaders = await googleUser.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);

      // Crea un'istanza dell'API di Google Drive
      var driveApi = drive.DriveApi(authenticateClient);

      // Crea i metadati del file
      var driveFile = drive.File();
      driveFile.name = file.path.split('/').last;
      driveFile.mimeType = 'text/csv';

      // Imposta la cartella di destinazione (l'ID della cartella condivisa)
      driveFile.parents = ['1J_b0COu6l5SEfIaNqz3P4PqG2cZ2hObj'];

      // Carica il file su Google Drive
      var response = await driveApi.files.create(
        driveFile,
        uploadMedia: drive.Media(file.openRead(), file.lengthSync()),
      );

      print('File uploaded successfully with ID: ${response.id}');
    } catch (error) {
      print('Error uploading file to Google Drive: $error');
    }
  }

  Future<void> uploadDataToDriveIfLoggedIn(File csvFile) async {
    if (_googleUser != null) {
      // Utente autenticato, carica su Google Drive
      await uploadFileToDrive(csvFile);
    } else {
      print('User not signed in, skipping Google Drive upload');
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
          'Note'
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
            row.suggested_dose == -0.1
                ? "suggestion off"
                : row.suggested_dose.toStringAsFixed(0),
            row.note,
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
          'Note'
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
            row.suggested_dose == -0.1
                ? "suggestion off"
                : row.suggested_dose.toStringAsFixed(0),
            row.isModifiedBG,
            row.isModifiedGIR,
            row.isDeleted,
            row.note,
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
    await fileFinal.writeAsString(csvStringFinal);

    // Salva il file con tutti i dati
    final filePathFull = '${directory.path}/ExperimentData${IdExp}Full.csv';
    File fileFull = File(filePathFull);
    await fileFull.writeAsString(csvStringFull);

    // if (mounted) {
    //   ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
    //     SnackBar(
    //       content: Text('Data exported to ${directory.path}'),
    //     ),
    //   );
    // }
  }
}

// Helper class per gestire le richieste autenticate
class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class DropboxService {
  final String accessToken =
      'sl.B_AXL1U724bCqmZD6j4_cUoFUvXsExJESb6G2rC9-HmmzCuk59zkZdK3vNGgn4XG4SN2N5zp1yVOV-j6oFQTgpkECHfg_5z-40BT7mXoMzE9XxvF0CBCikFH5gn8Aj_cCgtXYJX1Le5d'; // Inserisci qui il tuo access token generato da Dropbox

  Future<void> uploadFileToDropbox(File file, String dropboxPath) async {
    try {
      final url = Uri.parse('https://content.dropboxapi.com/2/files/upload');
      final headers = {
        'Authorization': 'Bearer $accessToken',
        'Dropbox-API-Arg':
            '{"path": "$dropboxPath", "mode": "overwrite", "autorename": true, "mute": false}',
        'Content-Type': 'application/octet-stream',
      };

      final bytes = await file.readAsBytes();
      final response = await http.post(url, headers: headers, body: bytes);

      if (response.statusCode == 200) {
        print('File uploaded successfully to Dropbox');
      } else {
        print(
            'Failed to upload file. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (error) {
      print('Error uploading file to Dropbox: $error');
    }
  }
}

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Funzione per ottenere il nome del file senza pacchetto 'path'
  String getFileName(File file) {
    return file.path.split('/').last;
  }

  Future<void> uploadFileToFirebase(File file) async {
    try {
      String fileName =
          getFileName(file); // Usa la funzione per ottenere il nome del file
      Reference storageRef = _storage.ref().child(
          'experiment_data/$fileName'); // Salva i file nella cartella 'experiment_data'

      UploadTask uploadTask = storageRef.putFile(file);

      TaskSnapshot taskSnapshot = await uploadTask;
      String downloadUrl = await taskSnapshot.ref.getDownloadURL();

      print(
          'File uploaded to Firebase successfully. Download URL: $downloadUrl');
    } catch (error) {
      print('Error uploading file to Firebase: $error');
    }
  }
}
