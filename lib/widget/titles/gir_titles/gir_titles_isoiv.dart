import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class DoseTitlesGlucoseISOIV {
  static getTitleData(BuildContext context, double minX, double maxX) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    final girString = isEnglish
        ? ChartsTitlesStringsEn.GIR
        : isItalian
            ? ChartsTitlesStringsIt.GIR
            : ChartsTitlesStringsDe.GIR;
    final timeString = isEnglish
        ? ChartsTitlesStringsEn.time
        : isItalian
            ? ChartsTitlesStringsIt.time
            : ChartsTitlesStringsDe.time;

    // Generiamo esplicitamente i valori da visualizzare sull'asse Y (da 0.0 a 20.0 con intervallo di 0.2)
    final List<double> valuesToShow =
        List.generate(101, (index) => index * 0.2 * 600);

    // Tolleranza per evitare problemi di confronto con valori in virgola mobile
    const double tolerance = 0.01;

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
          interval: 0.2 * 600, // Intervallo di 0.2 per l'asse Y
          getTitlesWidget: (value, TitleMeta meta) {
            // Confrontiamo con una tolleranza
            if (valuesToShow.any((val) => (val - value).abs() < tolerance)) {
              return Text(
                value.toStringAsFixed(
                    0), // Mostra i valori con una cifra decimale
                style: TextStyle(
                  color: GluclasAppThemeData.chartNumbersColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 8, // Aumenta la dimensione del testo se necessario
                ),
              );
            }
            return Container(); // Non mostrare nulla se il valore non è nella lista
          },
        ),
        axisNameWidget: Padding(
          padding: EdgeInsets.only(left: 35, top: 1),
          child: Text(girString,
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
        axisNameWidget: Text(timeString,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: GluclasAppThemeData.smallerFontSize,
                color: GluclasAppThemeData.textColor)),
        axisNameSize: 15,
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
