import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
  final List<Color> gradientColors = [
    const Color(0xff23b6e6),
    const Color(0xff02d39a),
  ];
  //double maxX = 768; // 32 campionamenti da 24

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
                        backgroundColor: Colors.white,
                        clipData: FlClipData.all(),
                        minX: minX,
                        maxX: maxX,
                        minY: 25,
                        maxY: 160,
                        lineTouchData: LineTouchData(enabled: true),
                        titlesData: BgTitlesHypo.getTitleData(),
                        gridData: FlGridData(
                          show: true,
                          verticalInterval: 5,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Color.fromARGB(255, 218, 220, 220),
                              strokeWidth: 1,
                            );
                          },
                          drawVerticalLine: true,
                          getDrawingVerticalLine: (value) {
                            return FlLine(
                              color: Color.fromARGB(255, 218, 220, 220),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                              color: const Color(0xff37434d), width: 1),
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
                            color: Colors.green,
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
                            color: Colors.green,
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
