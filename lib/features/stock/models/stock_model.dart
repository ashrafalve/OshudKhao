import 'package:hive/hive.dart';

part 'stock_model.g.dart';

@HiveType(typeId: 3)
class StockModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String medicineId;

  @HiveField(2)
  late int currentCount;

  @HiveField(3)
  late double dailyUsageRate;

  @HiveField(4)
  late DateTime lastRefillDate;

  @HiveField(5)
  late int refillAmount;

  @HiveField(6)
  late String type; // 'refill' | 'deduct'

  @HiveField(7)
  late DateTime timestamp;

  StockModel({
    required this.id,
    required this.medicineId,
    required this.currentCount,
    required this.dailyUsageRate,
    required this.lastRefillDate,
    required this.refillAmount,
    required this.type,
    required this.timestamp,
  });

  int get estimatedDaysRemaining {
    if (dailyUsageRate <= 0) return 999;
    return (currentCount / dailyUsageRate).floor();
  }
}
