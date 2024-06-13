import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
  // List<double> referenceCurve = [
  //   153.590,
  //   153.5901,
  //   153.5902,
  //   153.5903,
  //   153.5904,
  //   153.5905,
  //   153.5906,
  //   154.62,
  //   159.29,
  //   166.43,
  //   174.52,
  //   182.62,
  //   190.17,
  //   196.88,
  //   202.63,
  //   207.37,
  //   211.13,
  //   213.95,
  //   215.90,
  //   217.07,
  //   217.55,
  //   217.41,
  //   216.76,
  //   215.66,
  //   214.19,
  //   212.43,
  //   210.42,
  //   208.22,
  //   205.89,
  //   203.46,
  //   200.97,
  //   198.45,
  //   195.93,
  //   193.42,
  //   190.96,
  //   188.54,
  //   186.19,
  //   183.92,
  //   181.72,
  //   179.61,
  //   177.58,
  //   175.65,
  //   173.80,
  //   172.04,
  //   170.38,
  //   168.81,
  //   167.32,
  //   165.93,
  //   164.61,
  //   163.38,
  //   162.22
  // ];

  List<double> referenceCurve = ogttData[1];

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
                        minY: 110,
                        maxY: 280,
                        lineTouchData: LineTouchData(enabled: true),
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
                                .map((data) => FlSpot(data.time_tic.toDouble(),
                                    data.measurements.toDouble()))
                                .toList(),
                            isCurved: true,
                            curveSmoothness: 0.1,
                          ),
                          LineChartBarData(
                              spots: referenceCurve.map((value) {
                                final index = referenceCurve.indexOf(value);
                                return FlSpot(index.toDouble() * 5, value);
                              }).toList(),
                              isCurved: false,
                              color: Colors.black,
                              belowBarData: BarAreaData(show: false),
                              dashArray: [5, 5],
                              dotData: FlDotData(
                                show: true,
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
