import 'package:flutter/material.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:gluclas_app/screens/home.dart';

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
          title: const Text('Back to home'),
          content: const Text('Are you sure you want to go back to home?'),
          actions: <Widget>[
            ElevatedButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              child: const Text('Yes'),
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
                  (route) => false, // Remove all previous routes from the stack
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
          title: const Text('Stop experiment'),
          content: const Text(
              'Are you sure you want to stop the experiment? If you confirm you will not be able to add new measurements or doses.'),
          actions: <Widget>[
            ElevatedButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              child: const Text('Yes'),
              onPressed: () async {
                // Chiama la funzione stopExperiment del repository
                await repository.stopExperiment(experimentId);
                prefs.saveIsExperiment(false);

                // Ferma i timer e altre operazioni se necessario
                _controller.pause();
                _measurementdialogTimerController.pause();
                _dosedialogTimerController.pause();

                // Naviga alla tua pagina home e rimuovi tutte le route precedenti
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

  static void showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        var prefs = Provider.of<Preferences>(context, listen: false);
        return AlertDialog(
          title: const Text('Confirm'),
          content: const Text('Are you sure you want to go back?'),
          actions: <Widget>[
            ElevatedButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Chiudi il dialogo
              },
            ),
            ElevatedButton(
              child: const Text('Yes'),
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
