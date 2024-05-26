import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles.dart';

class GirChartHyper extends StatefulWidget {
  final List<FlSpot> dataPointsActual;
  final List<FlSpot> dataPointsSuggested;
  GirChartHyper(
      {required this.dataPointsActual, required this.dataPointsSuggested});

  @override
  State<GirChartHyper> createState() => _DoseLineChartWidgetState();
}

class _DoseLineChartWidgetState extends State<GirChartHyper> {
  final List<Color> gradientColors = [
    const Color(0xff23b6e6),
    const Color(0xff02d39a),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseRepository>(builder: (context, dbr, child) {
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();
      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentDataWithoutWrongDose(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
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
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Text('Actual Infusion'),
                        SizedBox(width: 16),
                        Container(
                          width: 12,
                          height: 12,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Text('Suggested Infusion'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ZoomableChart(
                        maxX: 40,
                        builder: (minX, maxX) {
                          return LineChart(
                            LineChartData(
                              backgroundColor: Colors.white,
                              clipData: FlClipData.all(),
                              minX: minX,
                              maxX: maxX,
                              minY: -0.2,
                              maxY: 3,
                              lineTouchData: LineTouchData(enabled: true),
                              titlesData: DoseTitlesGlucose.getTitleData(),
                              gridData: FlGridData(
                                show: true,
                                verticalInterval: 5,
                                horizontalInterval: 0.5,
                                getDrawingHorizontalLine: (value) {
                                  return FlLine(
                                    color: Color.fromARGB(255, 236, 237, 237),
                                  );
                                },
                                drawVerticalLine: true,
                                getDrawingVerticalLine: (value) {
                                  return FlLine(
                                    color: Color.fromARGB(255, 236, 237, 237),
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
                                    //  spots: widget.dataPointsActual,
                                    spots: snapshot.data!
                                        .map((data) => FlSpot(
                                            data.time_tic.toDouble(),
                                            data.manual_dose.toDouble()))
                                        .toList(),
                                    // isCurved: true,
                                    isStepLineChart: true,
                                    color: Colors.blue),
                                LineChartBarData(
                                  //  spots: widget.dataPointsActual,
                                  spots: snapshot.data!
                                      .where(
                                          (data) => data.suggested_dose != -0.1)
                                      .map((data) => FlSpot(
                                          data.time_tic.toDouble(),
                                          data.suggested_dose.toDouble()))
                                      .toList(),
                                  // isCurved: true,
                                  isStepLineChart: true,
                                  color: Colors.red,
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
