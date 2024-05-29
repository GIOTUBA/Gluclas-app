import 'package:flutter/material.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_eng.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_ita.dart';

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

// Funzione per mostrare il dialogo di conferma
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
        return AlertDialog(
          title: const Text(
            ConfirmationDialogsStrings.backToHome,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            ConfirmationDialogsStrings.sureBack,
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
              child: const Text(ConfirmationDialogsStrings.cancel),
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
              child: const Text(ConfirmationDialogsStrings.yes),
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

  void showConfirmationDialogStopped(
      BuildContext context, DatabaseRepository repository, int experimentId) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            ConfirmationDialogsStrings.stopExperiment,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            ConfirmationDialogsStrings.sureStop,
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
              child: const Text(ConfirmationDialogsStrings.cancel),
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
              child: const Text(ConfirmationDialogsStrings.yes),
              onPressed: () async {
                // Chiama la funzione stopExperiment del repository
                await repository.stopExperiment(experimentId);
                prefs.saveIsExperiment(false);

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

  static void showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        var prefs = Provider.of<Preferences>(context, listen: false);
        return AlertDialog(
          title: const Text(ConfirmationDialogsStrings.backToHome),
          content: Text(
            ConfirmationDialogsStrings.sureBack,
            style: TextStyle(fontSize: GluclasAppThemeData.smallFontSize),
          ),
          actions: <Widget>[
            ElevatedButton(
              child: const Text(ConfirmationDialogsStrings.cancel),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              child: const Text(ConfirmationDialogsStrings.yes),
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
