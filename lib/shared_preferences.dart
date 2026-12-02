import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  late SharedPreferences _pref;

  Future<void> init() async {
    _pref = await SharedPreferences.getInstance();
  }

  Future<bool> resetSettings() async {
    return _pref.clear();
  }

//experiment
  void saveIdExperiment(int IdExperiment) {
    _pref.setInt('IdExperiment', IdExperiment);
  }

  int getIdExperiment() {
    int IdExperiment = _pref.getInt('IdExperiment') ?? 0;
    return IdExperiment;
  }

//bool c'è non c'è exp
  void saveIsExperiment(bool IsExperiment) {
    _pref.setBool('IsExperiment', IsExperiment);
  }

  bool getIsExperiment() {
    bool IsExperiment = _pref.getBool('IsExperiment') ?? false;
    return IsExperiment;
  }

  void changeIsExperiment() {
    bool isExperiment = true;
    _pref.setBool('IsExperiment', isExperiment);
  }

//Measurement Timer (SECOND)
  void saveTimerMeasurement(String Timer) {
    _pref.setString('Timer', Timer);
  } //NO

  //Dose Timer (THIRD)
  void saveTimerDose(String Timer) {
    _pref.setString('Timer', Timer);
  } //NO

//save last measurement
  void saveLastMeasurement(double LastMeasurement) {
    _pref.setDouble('LastMeasurement', LastMeasurement);
  } //NO

  double getLastMeasurement() {
    double LastMeasurement = _pref.getDouble('LastMeasurement') ?? 0;
    return LastMeasurement;
  } //NO

  void saveLastMeasurementTime(String LastMeasurementTime) {
    _pref.setString('LastMeasurementTime', LastMeasurementTime);
  } //NO

  String getLastMeasurementTime() {
    String LastMeasurementTime =
        _pref.getString('LastMeasurementTime') ?? 'no Dose already inserted';
    return LastMeasurementTime;
  } //NO

  //save last dose
  void saveLastDose(double LastDose) {
    _pref.setDouble('LastDose', LastDose);
  } //NO

  double getLastDose() {
    double LastDose = _pref.getDouble('LastDose') ?? 0;
    return LastDose;
  } //NO

  void saveLastDoseTime(String LastDoseTime) {
    _pref.setString('LastDoseTime', LastDoseTime);
  } //NO

  String getLastDoseTime() {
    String LastDoseTime =
        _pref.getString('LastDoseTime') ?? 'no dose already inserted';
    return LastDoseTime;
  } //NO

  //save last sampling time
  void saveLastSamplingTime(double LastSamplingTime) {
    _pref.setDouble('LastSamplingTime', LastSamplingTime);
  } //NO

  double getLastSamplingTime() {
    double LastSamplingTime = _pref.getDouble('LastSamplingTime') ?? 0;
    return LastSamplingTime;
  } //NO

  //save last measurement
  void saveLastTic(int Tic) {
    _pref.setInt('Tic', Tic);
  } //NO

  int getLastTic() {
    int Tic = _pref.getInt('Tic') ?? 0;
    return Tic;
  } //NO

  void setTstart(DateTime tstart) {
    _pref.setString('tstart', tstart.toString());
  } //NO

  DateTime getTstart() {
    String tstart = _pref.getString('tstart') ?? '1971-10-10 10:10:10.000';
    DateTime tstart_datetime = DateTime.parse(tstart);
    return tstart_datetime;
  } //NO

  void setIsFirstRun(bool isFirstRun) {
    _pref.setBool('isFirstRun', isFirstRun);
  }

  bool getIsFirstRun() {
    bool isFirstRun = _pref.getBool('isFirstRun') ?? true;
    return isFirstRun;
  }

  void saveIdData(int IdExperiment) {
    _pref.setInt('IdExperiment', IdExperiment);
  } //NO

  //check dose_already_inserted
  void setDoseAlreadyInserted(bool doseAlreadyInserted) {
    _pref.setBool('doseAlreadyInserted', doseAlreadyInserted);
  }

  bool getDoseAlreadyInserted() {
    bool doseAlreadyInserted = _pref.getBool('doseAlreadyInserted') ?? false;
    return doseAlreadyInserted;
  }

  void setSuggestionOn(bool suggestionOn) {
    _pref.setBool('suggestionON', suggestionOn);
  }

  bool getSuggestionOn() {
    bool suggestionOn = _pref.getBool('suggestionON') ?? false;
    return suggestionOn;
  }

  bool getIsLanguageSelected() {
    return _pref.getBool('IsLanguageSelected') ?? false;
  }

  void setIsLanguageSelected(bool value) {
    _pref.setBool('IsLanguageSelected', value);
  }

  String getLanguageCode() {
    return _pref.getString('LanguageCode') ?? 'en';
  }

  void setLanguageCode(String languageCode) {
    _pref.setString('LanguageCode', languageCode);
  }

  // Salva il timeIndex
  void saveTimeIndex(int timeIndex) {
    _pref.setInt('timeIndex', timeIndex);
  }

  // Recupera il timeIndex
  int getTimeIndex() {
    return _pref.getInt('timeIndex') ?? 0; // Default a 0 se non esiste
  }
}
