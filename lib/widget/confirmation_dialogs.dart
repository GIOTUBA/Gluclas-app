import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';

import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';
import 'package:timer_count_down/timer_controller.dart';

class ConfirmationDialogs {
  final CountdownController _controller;
  final CountdownController _measurementdialogTimerController;
  final CountdownController _dosedialogTimerController;

  ConfirmationDialogs(
    this._controller,
    this._measurementdialogTimerController,
    this._dosedialogTimerController,
  );

// Function to show a confirmation dialog when the user wants to go back to the home page
  void showConfirmationDialogBack(
    BuildContext context, {
    CountdownController? controller,
    CountdownController? measurementDialogTimerController,
    CountdownController? doseDialogTimerController,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        var prefs = Provider.of<Preferences>(context, listen: false);
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);
        final isEnglish = languageProvider.currentLanguage == 'en';
        final isItalian = languageProvider.currentLanguage == 'it';
        final isGerman = languageProvider.currentLanguage == 'de';

        return AlertDialog(
          title: Text(
            isEnglish
                ? ConfirmationDialogsStringsEn.backToHome
                : isItalian
                    ? ConfirmationDialogsStringsIt.backToHome
                    : ConfirmationDialogsStringsDe.backToHome,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isEnglish
                ? ConfirmationDialogsStringsEn.sureBack
                : isItalian
                    ? ConfirmationDialogsStringsIt.sureBack
                    : ConfirmationDialogsStringsDe.sureBack,
            style: TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 15.0, vertical: 10.0),
                textStyle:
                    TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
              ),
              child: Text(
                isEnglish
                    ? ConfirmationDialogsStringsEn.cancel
                    : isItalian
                        ? ConfirmationDialogsStringsIt.cancel
                        : ConfirmationDialogsStringsDe.cancel,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 15.0, vertical: 10.0),
                textStyle:
                    TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
              ),
              child: Text(
                isEnglish
                    ? ConfirmationDialogsStringsEn.yes
                    : isItalian
                        ? ConfirmationDialogsStringsIt.yes
                        : ConfirmationDialogsStringsDe.yes,
              ),
              onPressed: () {
                prefs.saveIsExperiment(false);
                (controller ?? _controller).pause();
                (measurementDialogTimerController ??
                        _measurementdialogTimerController)
                    .pause();
                (doseDialogTimerController ?? _dosedialogTimerController)
                    .pause();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  HomePage.routename,
                  (route) =>
                      false, // Rimuovi tutte le route precedenti dallo stack
                );
              },
            ),
          ],
        );
      },
    );
  }

// Function to show a confirmation dialog when the user wants to stop the experiment
  void showConfirmationDialogStopped(
      BuildContext context, DatabaseRepository repository, int experimentId) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);
        final isEnglish = languageProvider.currentLanguage == 'en';
        final isItalian = languageProvider.currentLanguage == 'it';
        final isGerman = languageProvider.currentLanguage == 'de';
        return AlertDialog(
          title: Text(
            isEnglish
                ? ConfirmationDialogsStringsEn.stopExperiment
                : isItalian
                    ? ConfirmationDialogsStringsIt.stopExperiment
                    : ConfirmationDialogsStringsDe.stopExperiment,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isEnglish
                ? ConfirmationDialogsStringsEn.sureStop
                : isItalian
                    ? ConfirmationDialogsStringsIt.sureStop
                    : ConfirmationDialogsStringsDe.sureStop,
            style: TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 15.0, vertical: 10.0),
                textStyle:
                    TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
              ),
              child: Text(isEnglish
                  ? ConfirmationDialogsStringsEn.cancel
                  : isItalian
                      ? ConfirmationDialogsStringsIt.cancel
                      : ConfirmationDialogsStringsDe.cancel),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 15.0, vertical: 10.0),
                textStyle:
                    TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
              ),
              child: Text(isEnglish
                  ? ConfirmationDialogsStringsEn.yes
                  : isItalian
                      ? ConfirmationDialogsStringsIt.yes
                      : ConfirmationDialogsStringsDe.yes),
              onPressed: () async {
                // Chiama la funzione stopExperiment del repository
                await repository.stopExperiment(experimentId);
                prefs.saveIsExperiment(false);
                prefs.setDoseAlreadyInserted(false);

                // Ferma i timer e altre operazioni se necessario
                _controller.pause();
                _measurementdialogTimerController.pause();
                _dosedialogTimerController.pause();

                // Naviga alla tua pagina home e rimuovi tutte le route precedenti
                // ignore: use_build_context_synchronously
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  HomePage.routename,
                  (route) =>
                      false, // Rimuovi tutte le route precedenti dallo stack
                );
              },
            ),
          ],
        );
      },
    );
  }

// Function to show a confirmation dialog when the user wants to go back to the home page (no timers)
  static void showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);
        final isEnglish = languageProvider.currentLanguage == 'en';
        final isItalian = languageProvider.currentLanguage == 'it';
        final isGerman = languageProvider.currentLanguage == 'de';
        var prefs = Provider.of<Preferences>(context, listen: false);
        return AlertDialog(
          title: Text(isEnglish
              ? ConfirmationDialogsStringsEn.backToHome
              : isItalian
                  ? ConfirmationDialogsStringsIt.backToHome
                  : ConfirmationDialogsStringsDe.backToHome),
          content: Text(
            isEnglish
                ? ConfirmationDialogsStringsEn.sureBack
                : isItalian
                    ? ConfirmationDialogsStringsIt.sureBack
                    : ConfirmationDialogsStringsDe.sureBack,
            style: TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
          ),
          actions: <Widget>[
            ElevatedButton(
              child: Text(
                isEnglish
                    ? ConfirmationDialogsStringsEn.cancel
                    : isItalian
                        ? ConfirmationDialogsStringsIt.cancel
                        : ConfirmationDialogsStringsDe.cancel,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              child: Text(isEnglish
                  ? ConfirmationDialogsStringsEn.yes
                  : isItalian
                      ? ConfirmationDialogsStringsIt.yes
                      : ConfirmationDialogsStringsDe.yes),
              onPressed: () {
                prefs.saveIsExperiment(false);
                prefs.setSuggestionOn(false);

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  HomePage.routename,
                  (route) => false, // Remove all previous routes from the stack
                );
              },
            ),
          ],
        );
      },
    );
  }
}
