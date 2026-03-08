import 'package:hive/hive.dart';

part 'medicine_model.g.dart';

@HiveType(typeId: 0)
class MedicineModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? nameBn;

  @HiveField(3)
  late String type; // tablet/capsule/syrup/injection/drops

  @HiveField(4)
  late String dosage;

  @HiveField(5)
  late List<String> times; // ["08:00", "14:00", "21:00"]

  @HiveField(6)
  late String frequency; // daily/weekly/custom

  @HiveField(7)
  List<int> weekDays; // 1=Mon..7=Sun

  @HiveField(8)
  late DateTime startDate;

  @HiveField(9)
  DateTime? endDate;

  @HiveField(10)
  late String mealInstruction; // before/after/with

  @HiveField(11)
  late int stockCount;

  @HiveField(12)
  late int lowStockThreshold;

  @HiveField(13)
  late bool isActive;

  @HiveField(14)
  String? prescriptionId;

  @HiveField(15)
  late String color; // hex color for card

  @HiveField(16)
  String? profileId;

  @HiveField(17)
  DateTime? lastRefillDate;

  MedicineModel({
    required this.id,
    required this.name,
    this.nameBn,
    required this.type,
    required this.dosage,
    required this.times,
    required this.frequency,
    this.weekDays = const [],
    required this.startDate,
    this.endDate,
    required this.mealInstruction,
    required this.stockCount,
    required this.lowStockThreshold,
    required this.isActive,
    this.prescriptionId,
    required this.color,
    this.profileId,
    this.lastRefillDate,
  });

  bool get isLowStock => stockCount <= lowStockThreshold;

  bool get isScheduledToday {
    final now = DateTime.now();
    if (!isActive) return false;
    if (now.isBefore(startDate)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    if (frequency == 'daily') return true;
    if (frequency == 'weekly') {
      final weekday = now.weekday; // 1=Mon, 7=Sun
      return weekDays.contains(weekday);
    }
    return true;
  }
}
