import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class BgTitlesHyper {
  static getTitleData(BuildContext context) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    final bgString = isEnglish
        ? ChartsTitlesStringsEn.BG
        : isItalian
            ? ChartsTitlesStringsIt.BG
            : ChartsTitlesStringsDe.BG;
    final timeString = isEnglish
        ? ChartsTitlesStringsEn.time
        : isItalian
            ? ChartsTitlesStringsIt.time
            : ChartsTitlesStringsDe.time;
    return FlTitlesData(
      show: true,
      rightTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: false,
        ),
      ),
      topTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 10,
          getTitlesWidget: (value, TitleMeta meta) {
            final startValue = 140;
            final endValue = 260;
            final interval = 20;

            final valuesToShow = List.generate(
              ((endValue - startValue) / interval).toInt() + 1,
              (index) => startValue + index * interval,
            );

            print(
                'values to show $valuesToShow'); // Crea una lista con i valori desiderati
            if (valuesToShow.contains(value)) {
              return Text(
                value.toStringAsFixed(1),
                style: TextStyle(
                  color: GluclasAppThemeData.chartNumbersColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 8,
                ),
              );
            }
            return Container(); // Se non è un valore da visualizzare, restituisci un contenitore vuoto
          },
        ),
        axisNameWidget: Padding(
          padding: EdgeInsets.only(
              left: 35, top: 1), // Modifica la distanza verticale qui
          child: Text(bgString,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: GluclasAppThemeData.smallerFontSize,
                  color: GluclasAppThemeData.textColor)),
        ),
        axisNameSize: 20,
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            interval: 5,
            getTitlesWidget: (value, TitleMeta meta) {
              return Text(
                (value.toInt() % 5 == 0) ? value.toInt().toString() : '',
                style: TextStyle(
                  color: GluclasAppThemeData.chartNumbersColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 8,
                ),
              );
            }
            //  return Container(); // Se non è un valore da visualizzare, restituisci un contenitore vuoto
            //  },
            ),
        axisNameWidget: Text(timeString,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: GluclasAppThemeData.smallerFontSize,
                color: GluclasAppThemeData.textColor)),
        axisNameSize: 20,
      ),
    );
  }
}
