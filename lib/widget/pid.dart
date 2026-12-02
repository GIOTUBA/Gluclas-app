import 'package:gluclas_app/models/entities/entities.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'dart:math';

import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

class PIDController {
  double Kp;
  double Ki;
  double Kd;
  double Ts;
  double alpha;
  double reference;
  int minutesFromStart = 0;
  int minutesBetweenMeasurements = 0;
  double ticIndex = 0;
  double reference_old = 0;
  List<double> ogttCurve = [];
  double? weight = 1.0; // Valore di default per weight
  double? glucose_conc = 1;
  // int timeIndex = 0;
  int? _minTimeValue; // Aggiungi il valore _minTimeValue

  PIDController(this.Kp, this.Ki, this.Kd, this.alpha, this.Ts, this.reference);

  // Metodo per caricare il valore di timeIndex dalle Shared Preferences
  // Future<void> loadTimeIndex() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   timeIndex = prefs.getInt('timeIndex') ?? 0; // Se non esiste, parte da 0
  // }

  // // Metodo per salvare il valore di timeIndex nelle Shared Preferences
  // Future<void> saveTimeIndex() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   await prefs.setInt('timeIndex', timeIndex);
  // }

  void updateOgttCurve(List<double> curve) {
    ogttCurve = curve;
  }

  // Metodo per impostare _minTimeValue
  void setMinTimeValue(int minTimeValue) {
    _minTimeValue = minTimeValue;
  }

  Future<void> setParametersFromExperiment(
      DatabaseRepository dbr, int idExp) async {
    final experimentInfo = await dbr.findOneExperiment(idExp);
    final experimentData = await dbr.findLastExperimentDataByIdExp(idExp);
    final penultimateExperimentData = await dbr.getLastTwoLines(idExp);

    if (experimentInfo != null) {
      String typeOfClamp = experimentInfo.typeofclamp;
      int ticGlobal = experimentData!.time_tic;
      DateTime tStart = experimentInfo.tStart;
      print("questa è tStart $tStart");
      // tStart = DateTime(
      //     experimentInfo.tStart.year,
      //     experimentInfo.tStart.month,
      //     experimentInfo.tStart.day,
      //     experimentInfo.tStart.hour,
      //     experimentInfo.tStart.minute);
      print("questa è tStart dopo$tStart");
      DateTime tNow = experimentData.time_measurement;
      minutesFromStart = tNow.difference(tStart).inMinutes;
      DateTime penultimateMeasurementTime = penultimateExperimentData.length > 1
          ? penultimateExperimentData[1]?.time_measurement ?? tNow
          : tNow;
      minutesBetweenMeasurements =
          tNow.difference(penultimateMeasurementTime).inMinutes;
      ticIndex = ticGlobal / 5;
      print("questa è ticGloball $ticGlobal");
      print("questa è minutesFromStart $minutesFromStart");
      print("questa è minutesBetweenMeasurements $minutesBetweenMeasurements");

      // Imposta i parametri in base al tipo di clamp
      if (typeOfClamp == OnboardingStringsEn.hyperglycemic ||
          typeOfClamp == OnboardingStringsIt.hyperglycemic ||
          typeOfClamp == OnboardingStringsDe.hyperglycemic) {
        Kp = 0.02 * 18;
        Ki = 0.001 * 18;
        Kd = 0.002 * 18;
        reference = 230 / 18;
      } else if (typeOfClamp == OnboardingStringsEn.euglycemic ||
          typeOfClamp == OnboardingStringsIt.euglycemic ||
          typeOfClamp == OnboardingStringsDe.euglycemic) {
        Kp = 0.025 * 18;
        Ki = 0.003 * 18;
        Kd = 0.001 * 18;
        reference = 100 / 18;
      } else if (typeOfClamp == OnboardingStringsEn.hypoglycemic ||
          typeOfClamp == OnboardingStringsIt.hypoglycemic ||
          typeOfClamp == OnboardingStringsDe.hypoglycemic) {
        Kp = 0.02 * 18;
        Ki = 0.001 * 18;
        Kd = 0.001 * 18;
        reference = 50 / 18;
      } else if (typeOfClamp == OnboardingStringsEn.isoIV ||
          typeOfClamp == OnboardingStringsIt.isoIV ||
          typeOfClamp == OnboardingStringsDe.isoIV) {
        Kp = 0.02 * 18;
        Ki = 0.001 * 18;
        Kd = 0.001 * 18;
        alpha = 1.25 * 18;
      }
    }
    weight = experimentInfo?.pzweight;
    glucose_conc = experimentInfo?.glucose_concentration;
  }

  ControlAction calculate(double measurement, double measurement_before,
      double sumError, double Ts) {
    print("questo è sumError: $sumError");
    print("questo è measurement_before: $measurement_before");
    print("questo è measurement: $measurement");

    if (_minTimeValue == null) {
      throw Exception("Il valore _minTimeValue non è stato inizializzato!");
    }

    if (measurement_before == -66) {
      measurement_before = measurement;
    }
    double FF = 0;
    if (ogttCurve.isNotEmpty) {
      // loadTimeIndex();
      // reference = ogttCurve[ticIndex.toInt()];
      // if (ticIndex == 0) {
      //   reference_old = ogttCurve[ticIndex.toInt()];
      // } else {
      //   reference_old = ogttCurve[ticIndex.toInt() - 1];   // QUI CON CAMPIONAMENTO UNIFORME
      // }

      reference = ogttCurve[minutesFromStart - _minTimeValue!];
      print("minutes from start: $minutesFromStart");
      print("");
      if (minutesFromStart == _minTimeValue) {
        reference_old = ogttCurve[minutesFromStart - _minTimeValue!];
      } else {
        reference_old = ogttCurve[
            minutesFromStart - _minTimeValue! - minutesBetweenMeasurements];
      }

      // timeIndex++;
    }

    print("questa è Ts: $Ts");

    // DEVI AGGIUNGERE IL CHECK SUL TIPO DI CLAMP PERCHè UNA VOLTA CHE FAI UN ISO-IV POI OGTTCURVE è SEMPRE NON EMPTY QUINDI GLI ALTRI CLAMP USANO L'OGTT COME REFERENCE

    print('questa è ref $reference');
    print('questa è ref old $reference_old');
    // print('questa è timeIndex $timeIndex');
    print('questa è tic $ticIndex');

    double error = reference - measurement;
    print('questa è error= $error');
    double P = Kp * error;

    // print("questa èp ogttcurve $ogttCurve");
    // Azione Derivativa
    double D;
    if (Ts >= 2 && Ts <= 15) {
      D = ogttCurve.isNotEmpty
          ? Kd *
              (reference - reference_old - measurement + measurement_before) /
              Ts
          : -Kd * (measurement - measurement_before) / Ts;
    } else {
      D = 0;
    }

    // Azione Integrativa
    if (Ts <= 20) {
      sumError += (reference - 0.5 * (measurement + measurement_before)) * Ts;
      // sumError += error * Ts;
      sumError = max(0, sumError);
      sumError =
          min(sumError, 10000); // Limita l'integrale per evitare il windup
    } else {
      sumError = 0;
    }

    print("questo è sumError dopo : $sumError");
    double I = Ki * sumError;

    double u;
    double mean_weigth_prediabetics = 88;
// FF ACTION
    if (ogttCurve.isNotEmpty) {
      double ref_ff = ogttCurve[minutesFromStart - _minTimeValue! + 5];
      double ref_ff_old = ogttCurve[minutesFromStart - _minTimeValue!];
      // double increment = (ref_ff - ref_ff_old) /
      //     Ts;

      double increment = (ref_ff - ref_ff_old) / 5;

// DEVI ANCHE METTERE IL CHECK SUL VALORE FINALE
      print('questa è ref_ff $ref_ff');
      print('questa è ref_ff_old $ref_ff_old');
      print('questa è increment $increment');

      print("questa è alph $alpha");
      print("questa è weight $weight");
      if (weight == -1) {
        FF = alpha *
            increment *
            1.45 *
            mean_weigth_prediabetics /
            1000; // da mettere tutto in mg/min
        print("wiwigth null");
      } else {
        FF = alpha * increment * 1.45 * weight! / 1000;
      }
      print("questa è FF: $FF");

      u = P + I + D + FF;
      print("sono in non empty Ff");
    } else {
      u = P + I + D;
    }

    if (u < 0) {
      u = 0;
    }
    print("questa è glucose_conc: $glucose_conc");
    u = u * 60 / (glucose_conc! / 100); // from g/min to ml/h

    // u = u * 600; // convert in ml/h  (glucose 10%)
    // u = u * 300; // convert in ml/h  (glucose 20%)

    print("questa è P: ${P * 60 / (glucose_conc! / 100)}");
    print("questa è I: ${I * 60 / (glucose_conc! / 100)}");
    print("questa è D: ${D * 60 / (glucose_conc! / 100)}");
    print('questa è FF: ${FF * 60 / (glucose_conc! / 100)}');
    print('questa è u: $u');
    print('questa è sumError: ${sumError * 60 / (glucose_conc! / 100)}');

    return ControlAction(u, sumError, FF);
  }

  ControlAction calculateWithoutBG(double Ts, double sumError) {
    double FF = 0;

    if (ogttCurve.isNotEmpty) {
      double ref_ff = ogttCurve[minutesFromStart - _minTimeValue! + 5];
      double ref_ff_old = ogttCurve[minutesFromStart - _minTimeValue!];
      double increment = (ref_ff - ref_ff_old) / 5;

      print('questa è ref_ff $ref_ff');
      print('questa è ref_ff_old $ref_ff_old');
      print('questa è increment $increment');
      print("questa è alph $alpha");
      print("questa è weight $weight");
      double mean_weigth_prediabetics = 88;
      if (weight == -1) {
        FF = alpha * increment * 1.45 * mean_weigth_prediabetics / 1000;
      } else {
        FF = alpha * increment * 1.45 * weight! / 1000;
      }

      print("questa è FF: $FF");
    }

    double u = FF; // Solo l'azione FF senza errori

    if (u < 0) {
      u = 0;
    }

    print("questa è glucose_conc: $glucose_conc");
    u = u * 60 / (glucose_conc! / 100); // conversione da g/min a ml/h

    return ControlAction(u, sumError, FF); // Restituiamo solo FF
  }
}

class ControlAction {
  double action;
  double sumError;
  double FF;

  ControlAction(this.action, this.sumError, this.FF);
}
