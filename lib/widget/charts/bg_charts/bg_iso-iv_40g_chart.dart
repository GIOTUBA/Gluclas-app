import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_hyper.dart';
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
  List<double> referenceCurve = [
    153.590330400000,
    153.590344837830,
    153.590485164979,
    153.590883355729,
    153.591611345565,
    153.592687532534,
    153.594095460449,
    154.628215812256,
    159.290866474421,
    166.432026414745,
    174.529939701110,
    182.627179298575,
    190.177182801130,
    196.889852004403,
    202.636305637793,
    207.378082223446,
    211.132354294916,
    213.950429745826,
    215.903857282322,
    217.075124372321,
    217.551302526059,
    217.419691181942,
    216.764873173858,
    215.666791506738,
    214.199572148840,
    212.430890708785,
    210.421731254235,
    208.226422350343,
    205.892863291821,
    203.462875014883,
    200.972626861650,
    198.453103298125,
    195.930584654626,
    193.427123588339,
    190.961004759882,
    188.547179569243,
    186.197671031165,
    183.921946240433,
    181.726505533748,
    179.613415819224,
    177.586905784978,
    175.649957769803,
    173.804134672001,
    172.049887374908,
    170.386781346057,
    168.813672825089,
    167.328851077616,
    165.930156030184,
    164.615076880998,
    163.380835310664,
    162.224455839271
  ];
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
                        titlesData: BgTitlesHyper.getTitleData(context),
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
