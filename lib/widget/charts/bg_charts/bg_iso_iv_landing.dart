import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/widget/titles/bg_titles/bg_titles_iso-iv_40g.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

class BgChartISOLanding extends StatefulWidget {
  final List<FlSpot> dataPoints;
  BgChartISOLanding({required this.dataPoints});

  @override
  State<BgChartISOLanding> createState() => _MeasurementLineChartWidgetState();
}

class _MeasurementLineChartWidgetState extends State<BgChartISOLanding> {
  List<double> referenceCurve = [];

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

    if (exp != null) {
      setState(() {
        referenceCurve = ExperimentInfo.convertStringToList(exp.ogtt_curve);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseRepository>(builder: (context, dbr, child) {
      var prefs = Provider.of<Preferences>(context, listen: false);
      int idExp = prefs.getIdExperiment();
      return FutureBuilder<List<ExperimentData>>(
          future: dbr.findExperimentData(idExp),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // Log per verificare i dati ricevuti
              print('Data Points: ${widget.dataPoints}');
              print('Reference Curve: $referenceCurve');

              return ZoomableChart(
                maxX: 40,
                builder: (minX, maxX) {
                  // Calcola i limiti dell'asse Y basati sui dati
                  double minY = widget.dataPoints.isNotEmpty
                      ? widget.dataPoints
                              .map((e) => e.y)
                              .reduce((a, b) => a < b ? a : b) -
                          10
                      : 0;
                  double maxY = widget.dataPoints.isNotEmpty
                      ? widget.dataPoints
                              .map((e) => e.y)
                              .reduce((a, b) => a > b ? a : b) +
                          10
                      : 10;

                  return LineChart(
                    LineChartData(
                      backgroundColor: GluclasAppThemeData.tertiaryColor,
                      clipData: FlClipData.all(),
                      minX: minX,
                      maxX: maxX,
                      minY: minY,
                      maxY: maxY,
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
                          spots: widget.dataPoints,
                          isCurved: true,
                          color: Colors.blue,
                          dotData: FlDotData(show: true),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  );
                },
              );
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else {
              return Center(child: CircularProgressIndicator());
            }
          });
    });
  }
}
