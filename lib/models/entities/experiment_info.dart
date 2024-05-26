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
  final int pzweight;
  final int pzheight;
  final String typeofclamp;
  final String pzgroup;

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
      this.pzgroup);
}
