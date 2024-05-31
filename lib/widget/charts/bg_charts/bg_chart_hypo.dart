import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hypo.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';

class BgChartHypo extends StatefulWidget {
  final List<FlSpot> dataPoints;
  BgChartHypo({required this.dataPoints});

  @override
  State<BgChartHypo> createState() => _MeasurementLineChartWidgetState();
}

class _MeasurementLineChartWidgetState extends State<BgChartHypo> {
  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseRepository>(builder: (context, dbr, child) {
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();
      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentData(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return ZoomableChart(
                  maxX: 40,
                  builder: (minX, maxX) {
                    return LineChart(
                      LineChartData(
                        backgroundColor: GluclasAppThemeData.tertiaryColor,
                        clipData: FlClipData.all(),
                        minX: minX,
                        maxX: maxX,
                        minY: 25,
                        maxY: 160,
                        lineTouchData: LineTouchData(enabled: true),
                        titlesData: BgTitlesHypo.getTitleData(context),
                        gridData: FlGridData(
                          show: true,
                          verticalInterval: 5,
                          horizontalInterval: 10,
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
                                .map((data) => FlSpot(data.time_tic.toDouble(),
                                    data.measurements.toDouble()))
                                .toList(),
                            isCurved: true,
                            curveSmoothness: 0.1,
                          ),

                          // Aggiungi la retta costante a 230*0.9
                          LineChartBarData(
                            spots: [
                              FlSpot(-1, 50 * 0.8),
                              FlSpot(maxX, 50 * 0.8),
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
                              FlSpot(-1, 50),
                              FlSpot(maxX, 50),
                            ],
                            isCurved: false,
                            color: Colors.black,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(show: false),
                          ),

                          // Aggiungi la retta costante a 230*1.1
                          LineChartBarData(
                            spots: [
                              FlSpot(-1, 50 * 1.2),
                              FlSpot(maxX, 50 * 1.2),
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
                  });
            } else {
              return CircularProgressIndicator();
            }
          });
    });
  }
}
