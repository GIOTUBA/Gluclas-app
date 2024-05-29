import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_eng.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

class DoseTitlesGlucose {
  static getTitleData() => FlTitlesData(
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
              final valuesToShow = List.generate(
                  11,
                  (index) =>
                      index * 1); // Crea una lista con i valori desiderati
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
            child: Text(ChartsTitlesStrings.GIR,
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
              reservedSize: 21,
              interval: 5,
              getTitlesWidget: (value, TitleMeta meta) {
                /*final valuesToShow = List.generate(
                  21,
                  (index) =>
                      index * 24); // Crea una lista con i valori desiderati */
                return Text(
                  (value.toInt() % 5 == 0) ? value.toInt().toString() : '',
                  style: TextStyle(
                    color: Color(0xff68737d),
                    fontWeight: FontWeight.bold,
                    fontSize: 8,
                  ),
                );
              }
              //  return Container(); // Se non è un valore da visualizzare, restituisci un contenitore vuoto
              //  },
              ),
          axisNameWidget: Text(ChartsTitlesStrings.time,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: GluclasAppThemeData.smallerFontSize,
                  color: GluclasAppThemeData.textColor)),
          axisNameSize: 15,
        ),
      );
}
