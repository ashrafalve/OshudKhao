import 'package:hive/hive.dart';

part 'dose_log_model.g.dart';

@HiveType(typeId: 1)
class DoseLogModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String medicineId;

  @HiveField(2)
  late DateTime scheduledTime;

  @HiveField(3)
  DateTime? takenTime;

  @HiveField(4)
  late String status; // taken/missed/skipped/pending

  @HiveField(5)
  String? profileId;

  @HiveField(6)
  String? medicineName;

  DoseLogModel({
    required this.id,
    required this.medicineId,
    required this.scheduledTime,
    this.takenTime,
    required this.status,
    this.profileId,
    this.medicineName,
  });
}
