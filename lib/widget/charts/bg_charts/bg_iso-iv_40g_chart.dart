import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/widget/ogtt_data.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hyper.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_iso-iv_40g.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

class BgChartISO extends StatefulWidget {
  final List<FlSpot> dataPoints;
  BgChartISO({required this.dataPoints});

  @override
  State<BgChartISO> createState() => _MeasurementLineChartWidgetState();
}

class _MeasurementLineChartWidgetState extends State<BgChartISO> {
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
    tStart = DateTime(
        experimentInfo.tStart.year,
        experimentInfo.tStart.month,
        experimentInfo.tStart.day,
        experimentInfo.tStart.hour,
        experimentInfo.tStart.minute);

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
          ? referenceCurve_values.reduce((a, b) => a < b ? a : b) - 10
          : 0;
      double maxY = referenceCurve_values.isNotEmpty
          ? referenceCurve_values.reduce((a, b) => a > b ? a : b) + 20
          : 10;
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();

      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentData(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // Debug per visualizzare i valori temporali
              snapshot.data!.forEach((data) {
                print(
                    "Measurement: ${data.measurements}, Time: ${data.time_measurement}");
                print("tstart: $tStart");
              });
              return ZoomableChart(
                  maxX: 40,
                  builder: (minX, maxX) {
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
                            tooltipBgColor: Colors.blueAccent,
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((touchedSpot) {
                                if (touchedSpot.barIndex == 0) {
                                  // Mostra il tooltip solo per la serie reale (indice 0)
                                  return LineTooltipItem(
                                    '${touchedSpot.y}',
                                    const TextStyle(color: Colors.white),
                                  );
                                } else {
                                  // Se è la curva di riferimento, non mostrare il tooltip
                                  // return null;
                                  return LineTooltipItem('${touchedSpot.y}',
                                      const TextStyle(color: Colors.white));
                                }
                              }).toList();
                            },
                          ),
                          touchCallback: (FlTouchEvent event,
                              LineTouchResponse? response) {
                            if (event.isInterestedForInteractions &&
                                response != null) {
                              final touchedSpots = response.lineBarSpots;

                              if (touchedSpots != null &&
                                  touchedSpots.isNotEmpty) {
                                // Verifica se la serie toccata è quella dei dati reali (indice 0)
                                if (touchedSpots[0].barIndex == 0) {
                                  print(
                                      'Toccato valore reale: ${touchedSpots[0].y}');
                                }
                              }
                            }
                          },
                        ),
                        titlesData: BgTitlesISO.getTitleData(context),
                        gridData: FlGridData(
                          show: true,
                          verticalInterval: 5,
                          horizontalInterval: 20,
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
                          LineChartBarData(
                            spots: snapshot.data!
                                .map((data) => FlSpot(
                                    data.time_measurement
                                        .difference(tStart)
                                        .inMinutes
                                        .toDouble(), // Calcola la differenza in minuti normalizzata
                                    data.measurements.toDouble()))
                                .toList(),
                            isCurved: true,
                            curveSmoothness: 0.1,
                          ),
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
                              )),
                        ],
                      ),
                    );
                  });
            } else {
              return CircularProgressIndicator();
            }
          });
    });
  }
}
