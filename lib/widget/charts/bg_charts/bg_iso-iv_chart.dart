import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:gluclas_app/widget/ogtt_data.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hyper.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_iso-iv_40g.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_isoiv_experiment.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

class BgChartISO extends StatefulWidget {
  final List<FlSpot> dataPoints;
  final ZoomableController controller;

  BgChartISO({
    required this.dataPoints,
    required this.controller,
  });

  @override
  State<BgChartISO> createState() => _BgChartISOState();
}

class _BgChartISOState extends State<BgChartISO> {
  List<double> referenceCurve_values = [];
  List<double> referenceCurve_times = [];
  DateTime tStart = DateTime(2023, 12, 2, 15, 30, 0);

  @override
  void initState() {
    super.initState();
    _loadReferenceCurve();
  }

  Future<void> _loadReferenceCurve() async {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();

    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);
    var exp = await databaseRepository.findOneExperiment(idExp);
    var experimentInfo = await databaseRepository.findOneExperiment(idExp);
    tStart = experimentInfo!.tStart;
    print("questa è tStart $tStart");
    // tStart = DateTime(
    //     experimentInfo.tStart.year,
    //     experimentInfo.tStart.month,
    //     experimentInfo.tStart.day,
    //     experimentInfo.tStart.hour,
    //     experimentInfo.tStart.minute);

    if (exp != null) {
      setState(() {
        referenceCurve_values =
            ExperimentInfo.convertStringToList(exp.ogtt_curve);
        referenceCurve_times =
            ExperimentInfo.convertStringToList(exp.time_curve);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseRepository>(builder: (context, dbr, child) {
      double minY = referenceCurve_values.isNotEmpty
          ? referenceCurve_values.reduce((a, b) => a < b ? a : b) - 10 / 18
          : 0;
      double maxY = referenceCurve_values.isNotEmpty
          ? referenceCurve_values.reduce((a, b) => a > b ? a : b) + 20 / 18
          : 10 / 18;
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();

      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentData(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // Ordina i dati per time_measurement rispetto a tStart
              List<ExperimentData> sortedData = snapshot.data!;
              sortedData.sort(
                  (a, b) => a.time_measurement.compareTo(b.time_measurement));

              List<ExperimentData> originalData = sortedData
                  .where((data) =>
                      data.version == 1 &&
                      !data.isModifiedBG &&
                      !data.isDeleted &&
                      !data.isBGold)
                  .toList();

              Map<int, ExperimentData> latestModifiedDataMap = {};
              for (var data in sortedData) {
                // Se il dato è modificato (version > 1), memorizza solo l'ultima versione
                if (data.version > 1 && data.isModifiedBG && !data.isDeleted) {
                  if (!latestModifiedDataMap.containsKey(data.ID) ||
                      data.version > latestModifiedDataMap[data.ID]!.version) {
                    latestModifiedDataMap[data.ID] = data;
                  }
                }
              }

// Estrai solo l'ultima versione modificata dei dati
              List<ExperimentData> latestModifiedData =
                  latestModifiedDataMap.values.toList();

              List<ExperimentData> deletedData =
                  sortedData.where((data) => data.isDeleted).toList();

              List<ExperimentData> oldBGData =
                  sortedData.where((data) => data.isBGold).toList();

              return ZoomableChartISOIV(
                controller: widget.controller,
                initialMinY: 3, // Limiti Y per la misura
                initialMaxY: 12,
                builder: (minX, maxX, minY, maxY) {
                  return LineChart(
                    LineChartData(
                      backgroundColor: GluclasAppThemeData.tertiaryColor,
                      clipData: FlClipData.all(),
                      minX: minX,
                      maxX: maxX,
                      minY: minY,
                      maxY: maxY,
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          tooltipBgColor: Colors.grey.shade200,
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((touchedSpot) {
                              final xValue = touchedSpot.x.toStringAsFixed(
                                  0); // Valore del tempo arrotondato
                              final yValue = touchedSpot.y.toStringAsFixed(
                                  2); // Valore della dose arrotondato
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
                      titlesData:
                          BgTitlesISOExp.getTitleData(context, minX, maxX),
                      gridData: FlGridData(
                        show: true,
                        verticalInterval: 5,
                        horizontalInterval: 20 / 18,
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
                            color: GluclasAppThemeData.borderColor, width: 1),
                      ),
                      lineBarsData: [
                        // dati eliminati
                        LineChartBarData(
                          spots: deletedData
                              .map((data) => FlSpot(
                                  data.time_measurement
                                      .difference(tStart)
                                      .inMinutes
                                      .toDouble(),
                                  data.measurements.toDouble()))
                              .toList(),
                          isCurved: true,
                          curveSmoothness: 0.1,
                          color: GluclasAppThemeData.deletedDataColor,
                          barWidth: 0,
                        ),
                        // Dati non modificati e validi (BG != -1)
                        LineChartBarData(
                          spots: originalData
                              .where((data) =>
                                  data.measurements != -88 &&
                                  data.measurements != -66)
                              .map((data) => FlSpot(
                                  data.time_measurement
                                      .difference(tStart)
                                      .inMinutes
                                      .toDouble(),
                                  data.measurements.toDouble()))
                              .toList(),
                          isCurved: true,
                          curveSmoothness: 0.1,
                          color: GluclasAppThemeData.actualInfusionColor,
                        ),

                        // Dati modificati
                        LineChartBarData(
                          spots: latestModifiedData
                              .map((data) => FlSpot(
                                  data.time_measurement
                                      .difference(tStart)
                                      .inMinutes
                                      .toDouble(),
                                  data.measurements.toDouble()))
                              .toList(),
                          isCurved: true,
                          curveSmoothness: 0.1,
                          color: Colors.green,
                          barWidth: 0,
                        ),

                        // Dati vecchi
                        LineChartBarData(
                          spots: oldBGData
                              .map((data) => FlSpot(
                                  data.time_measurement
                                      .difference(tStart)
                                      .inMinutes
                                      .toDouble(),
                                  data.measurements.toDouble()))
                              .toList(),
                          isCurved: true,
                          curveSmoothness: 0.1,
                          color: Colors.green,
                          barWidth: 0,
                        ),

                        // Curva di riferimento
                        LineChartBarData(
                          show: true,
                          spots: List.generate(referenceCurve_values.length,
                              (index) {
                            return FlSpot(referenceCurve_times[index],
                                referenceCurve_values[index]);
                          }),
                          isCurved: false,
                          color: Colors.black,
                          belowBarData: BarAreaData(show: false),
                          dashArray: [5, 5],
                          dotData: FlDotData(
                            show: false,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                  radius: 3.2,
                                  color: Colors.black,
                                  strokeWidth: 0);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            } else {
              return CircularProgressIndicator();
            }
          });
    });
  }
}
