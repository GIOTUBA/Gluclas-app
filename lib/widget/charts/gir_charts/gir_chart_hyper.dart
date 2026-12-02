import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles_hyper.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/charts/zoomable_chart.dart';
import 'package:gluclas_app/widget/titles/gir_titles/gir_titles.dart';

class GirChartHyper extends StatefulWidget {
  final List<FlSpot> dataPointsActual;
  final List<FlSpot> dataPointsSuggested;

  GirChartHyper({
    required this.dataPointsActual,
    required this.dataPointsSuggested,
  });

  @override
  State<GirChartHyper> createState() => _DoseLineChartWidgetState();
}

class _DoseLineChartWidgetState extends State<GirChartHyper> {
  late DateTime tStart;

  Future<DateTime> _fetchExperimentStartTime(
      DatabaseRepository dbr, int idExp) async {
    var experimentInfo = await dbr.findOneExperiment(idExp);
    return experimentInfo!.tStart;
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

      final administeredGIR = isEnglish
          ? ChartsTitlesStringsEn.administeredGIR
          : isItalian
              ? ChartsTitlesStringsIt.administredGIR
              : ChartsTitlesStringsDe.administredGIR;

      final suggestedGIR = isEnglish
          ? ChartsTitlesStringsEn.suggestedGIR
          : isItalian
              ? ChartsTitlesStringsIt.suggestedGIR
              : ChartsTitlesStringsDe.suggestedGIR;

      return FutureBuilder<DateTime>(
          future: _fetchExperimentStartTime(dbr, idExp),
          builder: (context, startTimeSnapshot) {
            if (startTimeSnapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (startTimeSnapshot.hasError) {
              return Text('Error fetching start time');
            } else {
              tStart = startTimeSnapshot.data!;
              // tStart = DateTime(tStart.year, tStart.month, tStart.day,
              //     tStart.hour, tStart.minute);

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
                                        color: GluclasAppThemeData
                                            .actualInfusionColor),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(administeredGIR,
                                    style: TextStyle(
                                        fontSize:
                                            GluclasAppThemeData.smallFontSize -
                                                2)),
                                const SizedBox(width: 16),
                                Container(
                                  width: 12,
                                  height: 12,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: GluclasAppThemeData
                                          .suggestedInfusionColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(suggestedGIR,
                                    style: TextStyle(
                                        fontSize:
                                            GluclasAppThemeData.smallFontSize -
                                                2)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ZoomableChart(
                                maxX: 40,
                                builder: (minX, maxX) {
                                  return LineChart(
                                    LineChartData(
                                      backgroundColor:
                                          GluclasAppThemeData.tertiaryColor,
                                      clipData: FlClipData.all(),
                                      minX: minX,
                                      maxX: maxX,
                                      minY: -0.2,
                                      maxY: 3,
                                      lineTouchData:
                                          LineTouchData(enabled: true),
                                      titlesData:
                                          DoseTitlesHyper.getTitleData(context),
                                      gridData: FlGridData(
                                        show: true,
                                        verticalInterval: 5,
                                        horizontalInterval: 0.5,
                                        getDrawingHorizontalLine: (value) {
                                          return FlLine(
                                            color:
                                                GluclasAppThemeData.gridColor,
                                            strokeWidth: 1,
                                          );
                                        },
                                        drawVerticalLine: true,
                                        getDrawingVerticalLine: (value) {
                                          return FlLine(
                                            color:
                                                GluclasAppThemeData.gridColor,
                                            strokeWidth: 1,
                                          );
                                        },
                                      ),
                                      borderData: FlBorderData(
                                        show: true,
                                        border: Border.all(
                                            color:
                                                GluclasAppThemeData.borderColor,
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
                                                    data.manual_dose
                                                        .toDouble()))
                                                .toList(),
                                            isStepLineChart: true,
                                            color: GluclasAppThemeData
                                                .actualInfusionColor),
                                        LineChartBarData(
                                          spots: snapshot.data!
                                              .where((data) =>
                                                  data.suggested_dose != -0.1)
                                              .map((data) => FlSpot(
                                                  data.time_dose
                                                      .difference(tStart)
                                                      .inMinutes
                                                      .toDouble(),
                                                  data.suggested_dose
                                                      .toDouble()))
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
            }
          });
    });
  }
}
