import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart_iso.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles.dart';

class GirChartISO extends StatefulWidget {
  final List<FlSpot> dataPointsActual;
  final List<FlSpot> dataPointsSuggested;
  final double minX;
  final double maxX;
  final Function(double, double) onZoomChange;

  GirChartISO({
    required this.dataPointsActual,
    required this.dataPointsSuggested,
    required this.minX,
    required this.maxX,
    required this.onZoomChange,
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
    tStart = DateTime(
        experimentInfo.tStart.year,
        experimentInfo.tStart.month,
        experimentInfo.tStart.day,
        experimentInfo.tStart.hour,
        experimentInfo.tStart.minute);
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
                        minX: widget.minX,
                        maxX: widget.maxX,
                        onZoomChange: widget.onZoomChange,
                        builder: (minX, maxX) {
                          return LineChart(
                            LineChartData(
                              backgroundColor:
                                  GluclasAppThemeData.tertiaryColor,
                              clipData: FlClipData.all(),
                              minX: minX,
                              maxX: maxX,
                              minY: -0.05,
                              maxY: 1.5,
                              lineTouchData: LineTouchData(enabled: true),
                              titlesData:
                                  DoseTitlesGlucose.getTitleData(context),
                              gridData: FlGridData(
                                show: true,
                                verticalInterval: 5,
                                horizontalInterval: 0.2,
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
                                LineChartBarData(
                                  spots: snapshot.data!
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.manual_dose
                                              .toStringAsFixed(
                                                  2)))) // Approssimazione a due cifre decimali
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
                                        radius: 7,
                                        color: GluclasAppThemeData
                                            .actualInfusionColor,
                                        strokeWidth: 2,
                                        strokeColor: Colors.white,
                                      );
                                    },
                                  ),
                                ),
                                LineChartBarData(
                                  spots: snapshot.data!
                                      .where(
                                          (data) => data.suggested_dose != -0.1)
                                      .map((data) => FlSpot(
                                          data.time_dose
                                              .difference(tStart)
                                              .inMinutes
                                              .toDouble(),
                                          double.parse(data.suggested_dose
                                              .toStringAsFixed(
                                                  2)))) // Approssimazione a due cifre decimali
                                      .toList(),
                                  isStepLineChart: true,
                                  color: GluclasAppThemeData
                                      .suggestedInfusionColor,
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
