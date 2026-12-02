import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles_isoiv.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles.dart';

class GirChartISO extends StatefulWidget {
  final List<FlSpot> dataPointsActual;
  final List<FlSpot> dataPointsSuggested;
  final ZoomableController controller;

  GirChartISO({
    required this.dataPointsActual,
    required this.dataPointsSuggested,
    required this.controller,
  });

  @override
  State<GirChartISO> createState() => _DoseLineChartWidgetState();
}

class _DoseLineChartWidgetState extends State<GirChartISO> {
  DateTime tStart = DateTime(2023, 12, 2, 15, 30, 0);

  @override
  void initState() {
    super.initState();
    getTStart();
  }

  Future<void> getTStart() async {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();

    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);
    var experimentInfo = await databaseRepository.findOneExperiment(idExp);
    tStart = experimentInfo!.tStart;
    // tStart = DateTime(
    //     experimentInfo.tStart.year,
    //     experimentInfo.tStart.month,
    //     experimentInfo.tStart.day,
    //     experimentInfo.tStart.hour,
    //     experimentInfo.tStart.minute);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseRepository>(builder: (context, dbr, child) {
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();
      final languageProvider =
          Provider.of<LanguageProvider>(context, listen: false);
      final isEnglish = languageProvider.currentLanguage == 'en';
      final isItalian = languageProvider.currentLanguage == 'it';
      final isGerman = languageProvider.currentLanguage == 'de';

      final administredGIR = isEnglish
          ? ChartsTitlesStringsEn.administeredGIR
          : isItalian
              ? ChartsTitlesStringsIt.administredGIR
              : ChartsTitlesStringsDe.administredGIR;

      final suggestedGIR = isEnglish
          ? ChartsTitlesStringsEn.suggestedGIR
          : isItalian
              ? ChartsTitlesStringsIt.suggestedGIR
              : ChartsTitlesStringsDe.suggestedGIR;

      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentDataWithoutWrongDose(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              List<ExperimentData> sortedData = snapshot.data!;
              sortedData.sort((a, b) => a.time_dose.compareTo(b.time_dose));

// Filtra l'ultima versione di ciascun dato e separa quelli eliminati
              // Map<int, ExperimentData> latestDataMap = {};
              // List<ExperimentData> deletedData = [];

              // for (var data in sortedData) {
              //   if (data.isDeleted) {
              //     // Salva i dati eliminati per plottarli in grigio
              //     deletedData.add(data);
              //   } else {
              //     // Conserva solo la versione più recente dei dati non eliminati
              //     if (!latestDataMap.containsKey(data.ID) ||
              //         data.version > latestDataMap[data.ID]!.version) {
              //       latestDataMap[data.ID] = data;
              //     }
              //   }
              // }

              // List<ExperimentData> unmodifiedData = latestDataMap.values
              //     .where((data) => data.version == 1 && !data.isModifiedGIR)
              //     .toList();

              // List<ExperimentData> modifiedData = latestDataMap.values
              //     .where((data) => data.isModifiedGIR)
              //     .toList();

              List<ExperimentData> originalData = sortedData
                  .where((data) =>
                      data.version == 1 &&
                      !data.isModifiedGIR &&
                      !data.isDeleted &&
                      !data.isGIRold)
                  .toList();

              Map<int, ExperimentData> latestModifiedDataMap = {};
              for (var data in sortedData) {
                // Se il dato è modificato (version > 1), memorizza solo l'ultima versione
                if (data.version > 1 && data.isModifiedGIR && !data.isDeleted) {
                  if (!latestModifiedDataMap.containsKey(data.ID) ||
                      data.version > latestModifiedDataMap[data.ID]!.version) {
                    latestModifiedDataMap[data.ID] = data;
                  }
                }
              }

              List<ExperimentData> latestModifiedData =
                  latestModifiedDataMap.values.toList();

              List<ExperimentData> deletedData =
                  sortedData.where((data) => data.isDeleted).toList();

              List<ExperimentData> oldGIRData =
                  sortedData.where((data) => data.isGIRold).toList();

              return Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: GluclasAppThemeData.actualInfusionColor),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(administredGIR,
                            style: TextStyle(
                                fontSize:
                                    GluclasAppThemeData.smallFontSize - 3)),
                        const SizedBox(width: 16),
                        Container(
                          width: 12,
                          height: 12,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: GluclasAppThemeData.suggestedInfusionColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(suggestedGIR,
                            style: TextStyle(
                                fontSize:
                                    GluclasAppThemeData.smallFontSize - 3)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ZoomableChartISOIV(
                        controller: widget.controller,
                        initialMinY: -0.15 * 600, // Limiti Y per la dose
                        initialMaxY: 1.5 * 600,
                        builder: (minX, maxX, minY, maxY) {
                          return LineChart(
                            LineChartData(
                              backgroundColor:
                                  GluclasAppThemeData.tertiaryColor,
                              clipData: FlClipData.all(),
                              minX: minX,
                              maxX: maxX,
                              minY: minY,
                              maxY: maxY,
                              lineTouchData: LineTouchData(
                                enabled: true,
                                touchTooltipData: LineTouchTooltipData(
                                  getTooltipColor: defaultLineTooltipColor,
                                  getTooltipItems: (touchedSpots) {
                                    return touchedSpots.map((touchedSpot) {
                                      final xValue = touchedSpot.x
                                          .toStringAsFixed(
                                              0); // Valore del tempo arrotondato
                                      final yValue = touchedSpot.y
                                          .toStringAsFixed(
                                              0); // Valore della dose arrotondato
                                      return LineTooltipItem(
                                        '$xValue , $yValue', // Mostra sia tempo che dose
                                        TextStyle(
                                          color: touchedSpot.bar
                                              .color, // Usa il colore della linea per il testo
                                          fontWeight: FontWeight.bold,
                                        ),
                                      );
                                    }).toList();
                                  },
                                ),
                              ),
                              titlesData: DoseTitlesGlucoseISOIV.getTitleData(
                                  context, minX, maxX),
                              gridData: FlGridData(
                                show: true,
                                verticalInterval: 5,
                                horizontalInterval: 0.2 * 600,
                                getDrawingHorizontalLine: (value) {
                                  return FlLine(
                                    color: GluclasAppThemeData.gridColor,
                                    strokeWidth: 1,
                                  );
                                },
                                drawVerticalLine: true,
                                getDrawingVerticalLine: (value) {
                                  return FlLine(
                                    color: GluclasAppThemeData.gridColor,
                                    strokeWidth: 1,
                                  );
                                },
                              ),
                              borderData: FlBorderData(
                                show: true,
                                border: Border.all(
                                    color: GluclasAppThemeData.borderColor,
                                    width: 1),
                              ),
                              lineBarsData: [
                                // dati eliminati
                                LineChartBarData(
                                  spots: deletedData
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.manual_dose
                                              .toStringAsFixed(
                                                  0)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color: GluclasAppThemeData.deletedDataColor,
                                  barWidth: 0,
                                ),
// dati suggeriti
                                LineChartBarData(
                                  spots: snapshot.data!
                                      .where((data) =>
                                          data.suggested_dose != -77 &&
                                          !data.isModifiedGIR &&
                                          !data.isDeleted &&
                                          !data.isGIRold)
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.suggested_dose
                                              .toStringAsFixed(
                                                  0)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color: GluclasAppThemeData
                                      .suggestedInfusionColor,
                                  barWidth: 4.0,
                                  dashArray: [5, 5],
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter:
                                        (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius:
                                            8, // Dimensione più grande per i dati suggeriti
                                        color: GluclasAppThemeData
                                            .suggestedInfusionColor,
                                        strokeWidth: 2,
                                        strokeColor: Colors.white,
                                      );
                                    },
                                  ),
                                ),

                                // dati originali
                                LineChartBarData(
                                  spots: originalData
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.manual_dose
                                              .toStringAsFixed(
                                                  0)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color:
                                      GluclasAppThemeData.actualInfusionColor,
                                  barWidth: 4.0,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter:
                                        (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius:
                                            5, // Dimensione più piccola per i dati actual
                                        color: GluclasAppThemeData
                                            .actualInfusionColor,
                                        strokeWidth: 1,
                                        strokeColor: Colors.white,
                                      );
                                    },
                                  ),
                                ),
                                // dati modificati
                                LineChartBarData(
                                  spots: latestModifiedData
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.manual_dose
                                              .toStringAsFixed(
                                                  0)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color: GluclasAppThemeData.modifiedDataColor,
                                  barWidth: 0,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter:
                                        (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius:
                                            5, // Dimensione più piccola per i dati actual
                                        color: GluclasAppThemeData
                                            .modifiedDataColor,
                                        strokeWidth: 1,
                                        strokeColor: Colors.white,
                                      );
                                    },
                                  ),
                                ),

// dati vecchi GIR
                                LineChartBarData(
                                  spots: oldGIRData
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.manual_dose
                                              .toStringAsFixed(
                                                  0)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color: GluclasAppThemeData.modifiedDataColor,
                                  barWidth: 0,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter:
                                        (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius:
                                            5, // Dimensione più piccola per i dati actual
                                        color: GluclasAppThemeData
                                            .modifiedDataColor,
                                        strokeWidth: 1,
                                        strokeColor: Colors.white,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                  ),
                ],
              );
            } else {
              return CircularProgressIndicator();
            }
          });
    });
  }
}
