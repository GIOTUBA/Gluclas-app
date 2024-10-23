import 'package:floor/floor.dart';

@Entity(tableName: 'ExperimentInfo')
class ExperimentInfo {
  @PrimaryKey(autoGenerate: false)
  final int ID;
  final String pzId;
  final String pzgender;
  int ticGlobal = 0;
  DateTime tStart = DateTime(2023, 12, 2, 15, 30, 0);
  bool stopped = false;
  final int pzage;
  final double pzweight;
  final double pzheight;
  final String typeofclamp;
  final String pzgroup;
  final String ogtt_curve; // Usare String invece di List<double>
  final String time_curve;
  final double glucose_concentration;

  ExperimentInfo(
      this.ID,
      this.pzId,
      this.pzgender,
      this.ticGlobal,
      this.tStart,
      this.stopped,
      this.pzage,
      this.pzweight,
      this.pzheight,
      this.typeofclamp,
      this.pzgroup,
      this.ogtt_curve,
      this.time_curve,
      this.glucose_concentration);

  // Metodi di utilità per la conversione
  static String convertListToString(List<double> list) {
    return list.join(',');
  }

  static List<double> convertStringToList(String str) {
    return str.split(',').map((e) => double.parse(e)).toList();
  }
}
