import 'package:gluclas_app/models/repository/database_repository.dart';
import 'dart:math';

class PIDController {
  double Kp;
  double Ki;
  double Kd;
  double Ts;
  double reference;

  PIDController(this.Kp, this.Ki, this.Kd, this.Ts, this.reference);

  Future<void> setParametersFromExperiment(
      DatabaseRepository dbr, int idExp) async {
    final experimentInfo = await dbr.findOneExperiment(idExp);

    if (experimentInfo != null) {
      String typeOfClamp = experimentInfo.typeofclamp;

      // Imposta i parametri in base al tipo di clamp
      if (typeOfClamp == 'Hyperglycemic Clamp') {
        Kp = 0.02;
        Ki = 0.001;
        Kd = 0.002;
        reference = 230;
      } else if (typeOfClamp == 'Euglycemic Clamp') {
        Kp = 0.025;
        Ki = 0.003;
        Kd = 0.001;
        reference = 100;
      } else if (typeOfClamp == 'Hypoglycemic Clamp') {
        Kp = 0.02;
        Ki = 0.001;
        Kd = 0.001;
        reference = 50;
      }
    }
  }

  ControlAction calculate(
      double measurement, double measurement_before, double sumError) {
    double error = reference - measurement;
    double P = Kp * error;
    double D = -Kd * (measurement - measurement_before) / Ts;
    double Ie = sumError + error * Ts;
    Ie = max(0, Ie);
    Ie = min(Ie, 10000);
    sumError = Ie;

    double I = Ki * Ie;
    double u = P + I + D;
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
