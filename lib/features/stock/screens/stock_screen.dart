import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../core/utils/date_helper.dart';
import '../../medicines/models/medicine_model.dart';
import '../../../core/widgets/empty_state_widget.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(isBn ? 'স্টক ম্যানেজার' : 'Stock Manager')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<MedicineModel>('medicines').listenable(),
        builder: (context, Box<MedicineModel> box, _) {
          final profileId = context.read<AppProvider>().activeProfileId;
          final medicines =
              box.values
                  .where(
                    (m) =>
                        m.isActive &&
                        (profileId == null || m.profileId == profileId),
                  )
                  .toList()
                ..sort((a, b) => a.stockCount.compareTo(b.stockCount));

          if (medicines.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: isBn ? 'কোনো ওষুধ নেই' : 'No medicines',
              subtitle: isBn
                  ? 'প্রথমে ওষুধ যোগ করুন'
                  : 'Add medicines to track stock',
            );
          }

          final lowStockMedicines = medicines
              .where((m) => m.isLowStock)
              .toList();
          final okMedicines = medicines.where((m) => !m.isLowStock).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Low stock alerts
              if (lowStockMedicines.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text(
                        isBn
                            ? '${lowStockMedicines.length}টি ওষুধের স্টক কম!'
                            : '${lowStockMedicines.length} medicine(s) running low!',
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isBn ? '⚠️ কম স্টক' : '⚠️ Low Stock',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 8),
                ...lowStockMedicines.map(
                  (m) => _buildStockCard(context, m, isBn, isLow: true),
                ),
                const SizedBox(height: 16),
              ],
              if (okMedicines.isNotEmpty) ...[
                Text(
                  isBn ? '✅ পর্যাপ্ত স্টক' : '✅ Sufficient Stock',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 8),
                ...okMedicines.map(
                  (m) => _buildStockCard(context, m, isBn, isLow: false),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildStockCard(
    BuildContext context,
    MedicineModel med,
    bool isBn, {
    required bool isLow,
  }) {
    final typeColor = _getTypeColor(med.type);
    final totalCapacity = med.lowStockThreshold * 4;
    final percent = (med.stockCount / totalCapacity).clamp(0.0, 1.0);

    // Estimate days
    final dosePerDay = med.times.length;
    final daysLeft = dosePerDay > 0
        ? (med.stockCount / dosePerDay).floor()
        : 999;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isLow ? AppColors.error : typeColor).withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border(
          left: BorderSide(
            color: isLow ? AppColors.error : AppColors.success,
            width: 4,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                _getTypeEmoji(med.type),
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBn ? (med.nameBn ?? med.name) : med.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      med.dosage,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    med.stockCount.toString(),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: isLow ? AppColors.error : AppColors.success,
                    ),
                  ),
                  Text(
                    isBn ? 'বাকি' : 'left',
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation(
                isLow ? AppColors.error : AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.schedule, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                daysLeft < 999
                    ? (isBn
                          ? '$daysLeft দিন বাকি আছে'
                          : '$daysLeft days remaining')
                    : (isBn ? 'পর্যাপ্ত স্টক' : 'Sufficient stock'),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showRefillDialog(context, med, isBn),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        isBn ? 'রিফিল' : 'Refill',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRefillDialog(BuildContext context, MedicineModel med, bool isBn) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBn ? 'স্টক পুনরায় যোগ' : 'Refill Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isBn
                  ? '${med.name} — বর্তমান: ${med.stockCount}'
                  : '${med.name} — Current: ${med.stockCount}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: isBn ? 'যোগ করার পরিমাণ' : 'Amount to add',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBn ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = int.tryParse(controller.text) ?? 0;
              if (amount > 0) {
                med.stockCount += amount;
                med.lastRefillDate = DateTime.now();
                med.save();
              }
              Navigator.pop(context);
            },
            child: Text(isBn ? 'যোগ করুন' : 'Add'),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'tablet':
        return AppColors.tablet;
      case 'capsule':
        return AppColors.capsule;
      case 'syrup':
        return AppColors.syrup;
      case 'injection':
        return AppColors.injection;
      default:
        return AppColors.drops;
    }
  }

  String _getTypeEmoji(String type) {
    switch (type) {
      case 'tablet':
        return '💊';
      case 'capsule':
        return '🧪';
      case 'syrup':
        return '🥄';
      case 'injection':
        return '💉';
      default:
        return '💧';
    }
  }
}
