import 'package:flutter/foundation.dart';

class appProvider extends ChangeNotifier {
  appProvider() {
    _init();
  }
  bool doneInit = false;
  double? INR;
  double? timeINR;
  int remainingTime = 31;
  int ID = 0;
  DateTime tStart = DateTime(2022, 12, 2, 15, 30, 0);

  int idData = 0;
  double? measurements;
  DateTime? time_measurement;
  int idexp = 0;
  int? tic;

  void returnMeasurement(double measurement, double time) {
    INR = measurement;
    timeINR = time;
    notifyListeners();
  }

  void returnLineDbData(int idData) {
    idData = idData;
    idexp = idexp;
  }

  void returnRemainingTime(int RemainingTime) {
    remainingTime = RemainingTime;
    //  notifyListeners();
  }

  void returnSelectedID(int selectedID) {
    ID = selectedID;
  }

  void returnTstart(DateTime TStart) {
    tStart = TStart;
  }

  void returnSelectedIDdata(int selectedIDdata) {
    idData = selectedIDdata;
  }

// constructor of provider which manages the fetching of all data from the servers and then notifies the ui to build
  Future<void> _init() async {
    //await _fetchAndCalculate();
    //await getDataOfDay(showDate);

    doneInit = true;
    notifyListeners();
  }
}
