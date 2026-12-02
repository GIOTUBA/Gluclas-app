import 'package:flutter/material.dart';

/// [GluclasAppThemeData] is a custom [ThemeData] for this application.

class GluclasAppThemeData {
  // Application colors
  static const primaryColor = Color.fromRGBO(245, 245, 220, 1.0);
  static const secondaryColor = Colors.green;
  static const tertiaryColor = Colors.white;
  static const fourthColor = Color.fromARGB(255, 214, 22, 4);
  static const textColor = Colors.black;
  static const errorColor = Colors.red;
  static const gridColor = Color.fromARGB(255, 218, 220, 220);
  static const lineColor = Color.fromRGBO(137, 134, 134, 1);
  static final shadowColor = Colors.grey.withOpacity(0.3);
  static const trasparentColor = Colors.transparent;
  static final barrierColor = Colors.black.withOpacity(0.9);
  static const borderColor = Color.fromARGB(255, 55, 67, 77);
  static const actualInfusionColor = Colors.blue;
  static const suggestedInfusionColor = Colors.amber;
  static const chartNumbersColor = Color.fromARGB(255, 104, 115, 125);
  static const modifiedDataColor = Colors.green;
  static const deletedDataColor = Color.fromARGB(255, 200, 196, 196);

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
  static const smallestFontSize = 10.0;
  static const smallerFontSize = 12.0;
  static const smallFontSize = 16.0;
  static const mediumFontSize = 20.0;
  static const bigFontSize = 26.0;
  static const biggestFontSize = 33.0;

  static final titleTextStyle = TextStyle(
    fontSize: biggestFontSize, // Font più grande
    fontWeight: FontWeight.bold, //grassetto
    color: secondaryColor, //colore
  );
}
