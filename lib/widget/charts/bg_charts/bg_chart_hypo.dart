import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hyper.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hypo.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_eu.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';

class BgChartHypo extends StatefulWidget {
  final List<FlSpot> dataPoints;
  BgChartHypo({required this.dataPoints});

  @override
  State<BgChartHypo> createState() => _MeasurementLineChartWidgetState();
}

class _MeasurementLineChartWidgetState extends State<BgChartHypo> {
  late DateTime tStart;

  Future<DateTime> _fetchExperimentStartTime(
      DatabaseRepository dbr, int idExp) async {
    var experimentInfo = await dbr.findOneExperiment(idExp);
    tStart = experimentInfo!.tStart;
    return tStart;
  }

  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    int idExp = prefs.getIdExperiment();
    var databaseRepository =
        Provider.of<DatabaseRepository>(context, listen: false);

    return FutureBuilder<DateTime>(
      future: _fetchExperimentStartTime(databaseRepository, idExp),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          tStart = snapshot.data!;
          // tStart = DateTime(tStart.year, tStart.month, tStart.day, tStart.hour,
          //     tStart.minute);

          return FutureBuilder<List<ExperimentData>>(
            future: databaseRepository.findExperimentData(idExp),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else {
                return ZoomableChart(
                  maxX: 40,
                  builder: (minX, maxX) {
                    return LineChart(
                      LineChartData(
                        backgroundColor: GluclasAppThemeData.tertiaryColor,
                        clipData: FlClipData.all(),
                        minX: minX,
                        maxX: maxX,
                        minY: 25 / 18,
                        maxY: 160 / 18,
                        lineTouchData: LineTouchData(enabled: true),
                        titlesData: BgTitlesHypo.getTitleData(context),
                        gridData: FlGridData(
                          show: true,
                          verticalInterval: 5,
                          horizontalInterval: 10 / 18,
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
                          // Aggiungi le rette costanti come già definito
                          LineChartBarData(
                            spots: [
                              FlSpot(-1, 230 / 18 * 0.9),
                              FlSpot(maxX, 230 / 18 * 0.9),
                            ],
                            isCurved: false,
                            color: GluclasAppThemeData.secondaryColor,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(show: false),
                            dashArray: [5, 5],
                          ),

                          // Aggiungi la retta costante a 230
                          LineChartBarData(
                            spots: [
                              FlSpot(-1, 230 / 18),
                              FlSpot(maxX, 230 / 18),
                            ],
                            isCurved: false,
                            color: Colors.black,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(show: false),
                          ),

                          // Aggiungi la retta costante a 230*1.1
                          LineChartBarData(
                            spots: [
                              FlSpot(-1, 230 / 18 * 1.1),
                              FlSpot(maxX, 230 / 18 * 1.1),
                            ],
                            isCurved: false,
                            color: GluclasAppThemeData.secondaryColor,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(show: false),
                            dashArray: [5, 5],
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
            },
          );
        }
      },
    );
  }
}
