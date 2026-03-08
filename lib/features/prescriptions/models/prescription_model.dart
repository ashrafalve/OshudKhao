import 'package:hive/hive.dart';

part 'prescription_model.g.dart';

@HiveType(typeId: 2)
class PrescriptionModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String doctorName;

  @HiveField(2)
  late String hospitalName;

  @HiveField(3)
  late DateTime date;

  @HiveField(4)
  late List<String> imagePaths;

  @HiveField(5)
  late String notes;

  @HiveField(6)
  late List<String> linkedMedicineIds;

  @HiveField(7)
  String? profileId;

  PrescriptionModel({
    required this.id,
    required this.doctorName,
    required this.hospitalName,
    required this.date,
    required this.imagePaths,
    required this.notes,
    required this.linkedMedicineIds,
    this.profileId,
  });
}
