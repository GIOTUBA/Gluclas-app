import 'dart:async';

import 'package:another_flushbar/flushbar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/scheduler.dart';
import 'package:gluclas_app/screens/landing_isoiv.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_40g_chart.dart';
import 'package:gluclas_app/widget/charts/bg_charts/bg_iso-iv_dialog.dart';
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
import 'package:ml_linalg/linalg.dart';
import 'dart:math';

// This is the landing page, a transition page between the onboarding and the experiment

class SmoothingPage extends StatefulWidget {
  final String pzId;
  final String pzgender;
  final String typeofclamp;
  final int pzage;
  final double pzweight;
  final double pzheight;
  final String pzgroup;

  SmoothingPage({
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

class _SmoothingPageState extends State<SmoothingPage> {
  String? _filePath;
  List<List<dynamic>>? _csvData;
  int counterID = 0;
  List<FlSpot> dataPoints = [];
  String ogtt_curve_string = '';
  String time_string = '';

  static String convertListToString(List<double> list) {
    return list.join(',');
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
          DateTime.now(),
          false,
          widget.pzage,
          widget.pzweight,
          widget.pzheight,
          widget.typeofclamp,
          widget.pzgroup,
          ogttCurveStr, // Memorizza la curva OGTT smoothed come stringa
          timeCurveStr, // Memorizza i tempi smoothed come stringa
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
        DateTime.now(),
        false,
        widget.pzage,
        widget.pzweight,
        widget.pzheight,
        widget.typeofclamp,
        widget.pzgroup,
        '', // Nessun dato OGTT smoothed
        '', // Nessun dato sui tempi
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

      value = truncateToTwoDecimalPlaces(value);
      time = truncateToTwoDecimalPlaces(time);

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
                  child: BgChartISODialog(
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
                        showLongToast(Provider.of<LanguageProvider>(context,
                                        listen: false)
                                    .currentLanguage ==
                                'en'
                            ? LandingStringsEn.preparingExp
                            : Provider.of<LanguageProvider>(context,
                                            listen: false)
                                        .currentLanguage ==
                                    'it'
                                ? LandingStringsIt.preparingExp
                                : LandingStringsDe.preparingExp);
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
    id++;
    List<FlSpot> smoothedDataPoints_adjusted = [];
    if (_csvData != null && _csvData?.length == 2) {
      // Esegui l'elaborazione
      List<dynamic> timeValues = _csvData![0];
      List<dynamic> ogttValues = _csvData![1];
      // Applica il troncamento durante la conversione
      List<double> originalTimes = timeValues
          .map((t) =>
              truncateToTwoDecimalPlaces(double.tryParse(t.toString()) ?? 0.0))
          .toList();

      List<double> originalValues = ogttValues
          .map((v) =>
              truncateToTwoDecimalPlaces(double.tryParse(v.toString()) ?? 0.0))
          .toList();

// LINEAR INTERPOLATION E EXTERPOLATION PER I VALORI FUORI DA MAX (ORIGINAL TIMES)
      double timeStep = 5.0;
      double endSimulation = 240;

      List<double> newTimes =
          List.generate((endSimulation / 5).toInt() + 1, (i) => i * timeStep);

      // List<double> interpolatedValues =
      //     linearInterpolation(originalTimes, originalValues, newTimes);

      // print("interpolatedValues $interpolatedValues");
      // print("interpolated values length ${interpolatedValues.length}");

      // SMOOTHING NON PARAMETRICO CON CRITERIO DI DISCREPANZA

      // double Tburn = 2 * newTimes.last;
      // double Tv = 1;

      // List<double> extendedTimes = newTimes.map((t) => t + Tburn).toList();
      double burnFactor = 2;
      double Tburn = burnFactor * originalTimes.last;
      double Tv = 1;
      List<double> extendedTimes = originalTimes.map((t) => t + Tburn).toList();

      int m = 2;
      List<double> tv = List.generate(
          (endSimulation * (burnFactor + 1))
              .toInt(), // Questo genera elementi fino a extendedTimes.last
          (i) => (i + 1) * Tv // Somma 1 all'indice in modo che inizi da 1
          );

      print("tv $tv");
      print("tv length ${tv.length}");
      // Matrix B = createDiagonalMatrix(interpolatedValues);
      Matrix B = createDiagonalMatrix(originalValues);
      double sigma = 0.02;
      double sigma2 = sigma * sigma;

      Vector smoothedDataPoints_vector = await smoothDiscrepancy(
          extendedTimes, originalValues, B, sigma2, tv, m);

      List<double> adjustedTimes = extendedTimes.map((t) => t - Tburn).toList();
      print("adjustedTimes $adjustedTimes");
      int startIndex = (Tburn / Tv).toInt();
      int endIndex = tv.length;
      List<double> adjustedSmoothedValues = smoothedDataPoints_vector
          .toList()
          .sublist(startIndex, endIndex)
          .toList();
      print("adjustedSmoothedValues $adjustedSmoothedValues");
      // List<double> smoothedValues = smoothedDataPoints_vector.toList();
      // List<double> smoothed_and_interpolated_values =
      //     linearInterpolation(tv, smoothedValues, newTimes);
      print("length adjustedSmoothedValues ${adjustedSmoothedValues.length}");
      print("length tv ${tv.length}");

      tv = tv.sublist(0, adjustedSmoothedValues.length);

      // List<double> smoothed_and_interpolated_values_adjusted =
      //     linearInterpolation(tv, adjustedSmoothedValues, newTimes);   // QUI COMMENTO PER METTERE REF IN TS=1

      List<double> smoothed_and_interpolated_values_adjusted =
          adjustedSmoothedValues;

      List<double> truncatedValues = smoothed_and_interpolated_values_adjusted
          .map((value) => truncateToTwoDecimalPlaces(value))
          .toList();
      print("truncatedValues $truncatedValues");

      // List<FlSpot> smoothedDataPoints = convertToFlSpots(
      //     Vector.fromList(smoothed_and_interpolated_values), tv);

      List<double> tv_shifted_in_0 = tv.map((t) => t - 1).toList();

      time_string = convertListToString(tv_shifted_in_0);
      ogtt_curve_string = convertListToString(truncatedValues);
      print("time_string $time_string");
      print("ogtt_curve_string $ogtt_curve_string");
    }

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
  }

// Funzione per eseguire interpolazione lineare
  List<double> linearInterpolation(List<double> originalTimes,
      List<double> originalValues, List<double> newTimes) {
    List<double> interpolatedValues = [];

    // Calcolo del primo e dell'ultimo segmento di dati per l'extrapolazione
    double firstTime = originalTimes.first;
    double firstValue = originalValues.first;
    double secondTime = originalTimes[1];
    double secondValue = originalValues[1];
    double lastTime = originalTimes.last;
    double lastValue = originalValues.last;
    double penultimateTime = originalTimes[originalTimes.length - 2];
    double penultimateValue = originalValues[originalValues.length - 2];

    for (double t in newTimes) {
      bool foundSegment = false;

      // Extrapolazione all'inizio (prima del primo valore)
      if (t < firstTime) {
        double fraction = (t - firstTime) / (secondTime - firstTime);
        double extrapolatedValue =
            firstValue + fraction * (firstValue - secondValue);
        interpolatedValues.add(extrapolatedValue);
        foundSegment = true;
      }
      // Se t è oltre l'ultimo valore di originalTimes, fai l'extrapolazione alla fine
      else if (t > lastTime) {
        double fraction = (t - lastTime) / (lastTime - penultimateTime);
        double extrapolatedValue =
            lastValue + fraction * (lastValue - penultimateValue);
        interpolatedValues.add(extrapolatedValue);
        foundSegment = true;
      }
      // Controllo speciale per l'ultimo valore
      else if ((t - lastTime).abs() < 1e-6) {
        interpolatedValues.add(lastValue);
        foundSegment = true;
      } else {
        // Trova il segmento dove cade il tempo t
        for (int i = 0; i < originalTimes.length - 1; i++) {
          double t0 = originalTimes[i];
          double t1 = originalTimes[i + 1];
          double v0 = originalValues[i];
          double v1 = originalValues[i + 1];

          if (t >= t0 && t <= t1) {
            // Calcolo dell'interpolazione lineare
            double fraction = (t - t0) / (t1 - t0);
            double interpolatedValue = v0 + fraction * (v1 - v0);
            interpolatedValues.add(interpolatedValue);
            foundSegment = true;
            break;
          }
        }
      }

      // Se non trovi un segmento
      if (!foundSegment) {
        print("Valore non trovato per t = $t");
      }
    }

    return interpolatedValues;
  }

// Funzione per creare una matrice identità
  Matrix identityMatrix(int size) {
    List<List<double>> identity = List.generate(size, (i) {
      return List.generate(size, (j) => i == j ? 1.0 : 0.0);
    });
    return Matrix.fromList(identity);
  }

// Funzione per selezionare righe da una matrice
  Matrix selectRows(Matrix matrix, List<int> rowIndices) {
    List<List<double>> selectedRows =
        rowIndices.map((index) => matrix.getRow(index).toList()).toList();
    return Matrix.fromList(selectedRows);
  }

// Funzione per generare una matrice toeplitz
  Matrix toeplitz(Vector c, Vector r) {
    int n = c.length;
    List<List<double>> toeplitzMatrix = List.generate(n, (i) {
      return List.generate(n, (j) => (j >= i) ? r[j - i] : c[i - j]);
    });
    return Matrix.fromList(toeplitzMatrix);
  }

  Matrix createDiagonalMatrix(List<double> ys) {
    int n = ys.length;
    List<List<double>> matrix =
        List.generate(n, (i) => List.generate(n, (j) => 0.0));

    for (int i = 0; i < n; i++) {
      matrix[i][i] = ys[i] *
          ys[i]; // Imposta l'elemento diagonale con il quadrato di ys[i]
    }

    // Stampa la matrice per verificarla
    for (var row in matrix) {
      // print("smooth row in diag$row");
    }

    return Matrix.fromList(matrix);
  }

  Future<Vector> smoothDiscrepancy(List<double> ts, List<double> ys, Matrix B,
      double sigma2, List<double> tv, int m,
      [double? initialGamma]) async {
    //  Vector uhat = Vector.fromList(List.filled(49, 0.0));
    int tslength = ts.length;
    // print("smooth length ts $tslength");
    int ns = ys.length;
    // print("smooth ns $ns");
    int nv = tv.length;
    // print("smooth nv $nv");
    double passo = tv[1] - tv[0];

    // print("smooth B $B");

    // Vettore vt per indicizzare
    List<double> vt = List.filled(nv, 0.0);
    for (var k = 0; k < ns; k++) {
      double ct = ts[k] / passo;
      // print("smooth ct $ct");
      vt[ct.toInt() - 1] = 1.0;
    }

    // Matrici Gv e G
    Matrix Gv = identityMatrix(nv);
    // print(" smooth Gv $Gv");
    List<int> rowIndices = [];
    for (var i = 0; i < vt.length; i++) {
      if (vt[i] == 1.0) {
        rowIndices.add(i);
      }
    }
    Matrix G = selectRows(Gv, rowIndices);
    // print("smooth G $G");

    // Costruzione della matrice di smoothing F
    Matrix F;
    if (m == 0) {
      F = identityMatrix(nv);
    } else {
      Vector c = Vector.fromList([1.0, -1.0] + List.filled(nv - 2, 0.0));
      Vector r = Vector.fromList([1.0] + List.filled(nv - 1, 0.0));
      Matrix DELTA = toeplitz(c, r);
      F = DELTA;
      for (var k = 1; k < m; k++) {
        F = F * DELTA;
      }
    }
    print("smooth F $F");
    // Calcolo di sigmaU
    double epsilon = 1e-6;
    // Matrix sigmaU = (F.transpose() * F).inverse();
    Matrix sigmaU =
        (F.transpose() * F + Matrix.identity(F.rowCount) * epsilon).inverse();

    print("smooth sigmaU $sigmaU");

    // Vettore BI12
    Vector BI12 = Vector.fromList(
        List.generate(ns, (index) => 1.0 / sqrt(B[index][index])));
    // print("smooth BI12 $BI12");

    // Iterazioni per trovare gamma
    bool convergenza = false;
    int itergamma = 0;
    double gmin = 1e-10;
    double gmax = 1e+10;
    double gamma = initialGamma ??
        1.0; // Usa initialGamma se fornito, altrimenti default a 1.0
    Vector uhat = Vector.fromList([]);
    Vector res;

    while (!convergenza) {
      itergamma++;

      print("smooth gmin $gmin");
      print("smooth gmax $gmax");
      gamma = pow(10, (log(gmin) / ln10 + log(gmax) / ln10) / 2).toDouble();
      print("smooth gamma $gamma");

      // Matrix gammaB = G * sigmaU * G.transpose() + gamma * B;

      // Moltiplicazione scalare per ogni elemento della matrice B
      Matrix scaledB = B.mapElements((value) => gamma * value);
      // print("smooth scaledB $scaledB");

// Calcolo di gammaB
      Matrix gammaB = G * sigmaU * G.transpose() + scaledB;
      // print("smooth gammaB $gammaB");

      // uhat = sigmaU * G.transpose() * gammaB.inverse() * Vector.fromList(ys);
      uhat = (sigmaU * G.transpose() * gammaB.inverse() * Vector.fromList(ys))
          .toVector();
      print("smooth uhat iterazione $itergamma $uhat");
      print("smooth uhat_length ${uhat.length}");

      Vector yp = (G * uhat).toVector();
      res = Vector.fromList(ys) - yp;

      Vector rw = BI12 * res;
      double wrss = rw.dot(rw);

      if (wrss > ns * sigma2) {
        gmax = gamma;
      } else {
        gmin = gamma;
      }

      if ((wrss - ns * sigma2).abs() / wrss < 0.001) {
        convergenza = true;
      }
    }
    print("smooth uhat $uhat");
    print("trovato in iterazione $itergamma");
    return uhat; // Restituisce il segnale smussato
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
                    const SizedBox(height: 20),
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
                          style: const TextStyle(
                              fontSize: GluclasAppThemeData.bigFontSize),
                        ),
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
                            _csvData = [];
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
