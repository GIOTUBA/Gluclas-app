import 'package:flutter/material.dart';

/// [GluclasAppThemeData] is a custom [ThemeData] for this application.

class GluclasAppThemeData {
  // Application colors
  static final primaryColor = Color.fromRGBO(245, 245, 220, 1.0);
  static final secondaryColor = Colors.green;
  static final tertiaryColor = Colors.white;
  static final fourthColor = Color.fromARGB(255, 214, 22, 4);
  static final textColor = Colors.black;
  static final errorColor = Colors.red;
  static final gridColor = Color.fromARGB(255, 218, 220, 220);
  static final PIDdoseColor = Color.fromARGB(255, 4, 251, 168);
  static final lineColor = Color.fromRGBO(137, 134, 134, 1);
  static final shadowColor = Colors.grey.withOpacity(0.3);
  static final trasparentColor = Colors.transparent;
  static final barrierColor = Colors.black.withOpacity(0.9);
  static final borderColor = Color.fromARGB(255, 55, 67, 77);
  static final actualInfusionColor = Colors.blue;
  static final suggestedInfusionColor = Colors.red;
  static final chartNumbersColor = Color.fromARGB(255, 104, 115, 125);

  // Overall application theme data
  static final themeData = ThemeData(
    scaffoldBackgroundColor: primaryColor,
    appBarTheme: AppBarTheme(color: primaryColor),
    cardColor: tertiaryColor,
    popupMenuTheme: PopupMenuThemeData(
        surfaceTintColor: primaryColor,
        shadowColor: secondaryColor,
        color: tertiaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        )),
    colorScheme: ColorScheme.fromSeed(seedColor: tertiaryColor),
    useMaterial3: true,
    dialogTheme: DialogTheme(
        backgroundColor: tertiaryColor, surfaceTintColor: tertiaryColor),
  );

  // Text style of the application
  static final smallestFontSize = 10.0;
  static final smallerFontSize = 12.0;
  static final smallFontSize = 16.0;
  static final mediumFontSize = 20.0;
  static final bigFontSize = 26.0;
  static final biggestFontSize = 35.0;

  static final titleTextStyle = TextStyle(
    fontSize: biggestFontSize, // Font più grande
    fontWeight: FontWeight.bold, //grassetto
    color: secondaryColor, //colore
  );
}
