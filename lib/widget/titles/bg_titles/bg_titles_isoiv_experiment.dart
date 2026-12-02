import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class BgTitlesISOExp {
  static getTitleData(BuildContext context, double minX, double maxX) {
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

    // Calcola l'intervallo dinamico per i titoli sull'asse X basato su minX e maxX
    double xRange = maxX - minX;
    double xInterval = _getXInterval(xRange);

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
          interval: 1,
          getTitlesWidget: (value, TitleMeta meta) {
            List valuesToShow =
                List.generate(4001, (index) => -1000 + index * 1);

            if (valuesToShow.contains(value)) {
              return Text(
                value.toInt().toString(),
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
            interval: xInterval, // Usa l'intervallo dinamico basato sul range X
            getTitlesWidget: (value, TitleMeta meta) {
              return Text(
                (value.toInt() % xInterval == 0)
                    ? value.toInt().toString()
                    : '',
                style: TextStyle(
                  color: GluclasAppThemeData.chartNumbersColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 8,
                ),
              );
            }),
      ),
    );
  }

  // Funzione che calcola l'intervallo dei titoli X basato sul range corrente
  static double _getXInterval(double xRange) {
    if (xRange > 200) {
      return 50; // Intervallo maggiore se il range è molto grande
    } else if (xRange > 100) {
      return 20;
    } else if (xRange > 50) {
      return 10;
    } else if (xRange > 20) {
      return 5;
    } else {
      return 2; // Intervallo più piccolo per range ridotti
    }
  }
}
