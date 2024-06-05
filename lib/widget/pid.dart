import 'package:gluclas_app/models/repository/database_repository.dart';
import 'dart:math';

import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';

class PIDController {
  double Kp;
  double Ki;
  double Kd;
  double Ts;
  double reference;
  List<double> ogttCurve = [];
  int timeIndex = 0;

  PIDController(this.Kp, this.Ki, this.Kd, this.Ts, this.reference);

  void updateOgttCurve(List<double> curve) {
    ogttCurve = curve;
  }

  Future<void> setParametersFromExperiment(
      DatabaseRepository dbr, int idExp) async {
    final experimentInfo = await dbr.findOneExperiment(idExp);

    if (experimentInfo != null) {
      String typeOfClamp = experimentInfo.typeofclamp;

      // Imposta i parametri in base al tipo di clamp
      if (typeOfClamp == OnboardingStringsEn.hyperglycemic ||
          typeOfClamp == OnboardingStringsIt.hyperglycemic ||
          typeOfClamp == OnboardingStringsDe.hyperglycemic) {
        Kp = 0.02;
        Ki = 0.001;
        Kd = 0.002;
        reference = 230;
      } else if (typeOfClamp == OnboardingStringsEn.euglycemic ||
          typeOfClamp == OnboardingStringsIt.euglycemic ||
          typeOfClamp == OnboardingStringsDe.euglycemic) {
        Kp = 0.025;
        Ki = 0.003;
        Kd = 0.001;
        reference = 100;
      } else if (typeOfClamp == OnboardingStringsEn.hypoglycemic ||
          typeOfClamp == OnboardingStringsIt.hypoglycemic ||
          typeOfClamp == OnboardingStringsDe.hypoglycemic) {
        Kp = 0.02;
        Ki = 0.001;
        Kd = 0.001;
        reference = 50;
      } else if (typeOfClamp == OnboardingStringsEn.isoIV ||
          typeOfClamp == OnboardingStringsIt.isoIV ||
          typeOfClamp == OnboardingStringsDe.isoIV) {
        Kp = 0.02;
        Ki = 0.0085;
        Kd = 0.005;

        // List<double>? curveData = await dbr.getOgttCurve(idExp);
        // if (curveData != null) {
        //   updateOgttCurve(curveData);

        // QUI NON STAI USANDO DB DEVI PRENDERTI IN QUALCHE MODO IL VETTORE OGTT DAL DIALOG
        // }
      }
    }
  }

  ControlAction calculate(
      double measurement, double measurement_before, double sumError) {
    if (ogttCurve.isNotEmpty) {
      reference = ogttCurve[timeIndex];

      timeIndex += 1;
    }

    // DEVI AGGIUNGERE IL CHECK SUL TIPO DI CLAMP PERCHè UNA VOLTA CHE FAI UN ISO-IV POI OGTTCURVE è SEMPRE NON EMPTY QUINDI GLI ALTRI CLAMP USANO L'OGTT COME REFERENCE

    print('questa è ref $reference');
    double error = reference - measurement;
    double P = Kp * error;
    double D = -Kd * (measurement - measurement_before) / Ts;
    double Ie = sumError + error * Ts;
    Ie = max(0, Ie);
    Ie = min(Ie, 10000);
    sumError = Ie;

    double I = Ki * Ie;
    double u = P + I + D;

    print('questo è u: $u   ');

    if (u < 0) {
      u = 0;
    }

    return ControlAction(u, sumError);
  }
}

class ControlAction {
  double action;
  double sumError;

  ControlAction(this.action, this.sumError);
}
