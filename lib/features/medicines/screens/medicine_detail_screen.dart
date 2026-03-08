import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/notification_service.dart';
import '../models/medicine_model.dart';
import 'add_medicine_screen.dart';

class MedicineDetailScreen extends StatelessWidget {
  final MedicineModel medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;
    final typeColor = _getTypeColor(medicine.type);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: typeColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [typeColor, typeColor.withValues(alpha: 0.7)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        _getTypeEmoji(medicine.type),
                        style: const TextStyle(fontSize: 64),
                      ),
                    ],
                  ),
                ),
              ),
              title: Text(
                isBn ? (medicine.nameBn ?? medicine.name) : medicine.name,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddMedicineScreen(medicine: medicine),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: () => _confirmDelete(context, isBn),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Status toggle
                _buildStatusCard(context, isBn),
                const SizedBox(height: 16),
                // Details
                _buildInfoCard(isBn),
                const SizedBox(height: 16),
                // Times
                _buildTimesCard(isBn),
                const SizedBox(height: 16),
                // Stock
                _buildStockCard(context, isBn, typeColor),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            medicine.isActive ? Icons.check_circle : Icons.pause_circle,
            color: medicine.isActive ? AppColors.success : AppColors.textHint,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? 'অবস্থা' : 'Status',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  medicine.isActive
                      ? (isBn ? 'সক্রিয়' : 'Active')
                      : (isBn ? 'নিষ্ক্রিয়' : 'Inactive'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: medicine.isActive
                        ? AppColors.success
                        : AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: medicine.isActive,
            activeThumbColor: AppColors.success,
            onChanged: (v) async {
              medicine.isActive = v;
              await medicine.save();
              if (v) {
                await NotificationService().scheduleRepeatingNotification(
                  medicine,
                );
              } else {
                await NotificationService().cancelNotification(medicine.id);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(bool isBn) {
    final rows = [
      [isBn ? 'ডোজ' : 'Dosage', medicine.dosage],
      [isBn ? 'ধরন' : 'Type', _getTypeLabel(medicine.type, isBn)],
      [
        isBn ? 'খাওয়ার নির্দেশনা' : 'Meal Instruction',
        _getMealInstruction(medicine.mealInstruction, isBn),
      ],
      [
        isBn ? 'কতদিন পর পর' : 'Frequency',
        _getFrequency(medicine.frequency, isBn),
      ],
      [
        isBn ? 'শুরুর তারিখ' : 'Start Date',
        DateHelper.formatDate(medicine.startDate, bangla: isBn),
      ],
      if (medicine.endDate != null)
        [
          isBn ? 'শেষের তারিখ' : 'End Date',
          DateHelper.formatDate(medicine.endDate!, bangla: isBn),
        ],
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBn ? 'বিবরণ' : 'Details',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 130,
                    child: Text(
                      row[0],
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row[1],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimesCard(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBn ? 'সময়সূচি' : 'Dose Times',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: medicine.times
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          DateHelper.formatTime(t, bangla: isBn),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(BuildContext context, bool isBn, Color typeColor) {
    final percent = (medicine.stockCount / (medicine.lowStockThreshold * 3))
        .clamp(0, 1.0);
    final isLow = medicine.isLowStock;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isBn ? 'স্টক' : 'Stock',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              if (isLow)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber,
                        size: 14,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isBn ? 'কম স্টক!' : 'Low Stock!',
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                medicine.stockCount.toString(),
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: isLow ? AppColors.error : typeColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isBn ? 'বাকি' : 'remaining',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent.toDouble(),
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                isLow ? AppColors.error : typeColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showRefillDialog(context, isBn),
              icon: const Icon(Icons.add),
              label: Text(isBn ? 'স্টক পুনরায় যোগ' : 'Refill Stock'),
              style: ElevatedButton.styleFrom(
                backgroundColor: typeColor,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRefillDialog(BuildContext context, bool isBn) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBn ? 'স্টক পুনরায় যোগ' : 'Refill Stock'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: isBn ? 'পরিমাণ যোগ করুন' : 'Amount to add',
          ),
          autofocus: true,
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
                medicine.stockCount += amount;
                medicine.lastRefillDate = DateTime.now();
                medicine.save();
              }
              Navigator.pop(context);
            },
            child: Text(isBn ? 'যোগ করুন' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, bool isBn) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBn ? 'ওষুধ মুছুন' : 'Delete Medicine'),
        content: Text(
          isBn
              ? '${medicine.name} মুছে ফেলবেন? এই কাজ পূর্বাবস্থায় আনা যাবে না।'
              : 'Delete ${medicine.name}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBn ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await NotificationService().cancelNotification(medicine.id);
              await medicine.delete();
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(isBn ? 'মুছুন' : 'Delete'),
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
      case 'drops':
        return AppColors.drops;
      default:
        return AppColors.primary;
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
      case 'drops':
        return '💧';
      default:
        return '💊';
    }
  }

  String _getTypeLabel(String type, bool isBn) {
    if (isBn) {
      const labels = {
        'tablet': 'ট্যাবলেট',
        'capsule': 'ক্যাপসুল',
        'syrup': 'সিরাপ',
        'injection': 'ইনজেকশন',
        'drops': 'ড্রপ',
      };
      return labels[type] ?? type;
    }
    const labels = {
      'tablet': 'Tablet',
      'capsule': 'Capsule',
      'syrup': 'Syrup',
      'injection': 'Injection',
      'drops': 'Drops',
    };
    return labels[type] ?? type;
  }

  String _getMealInstruction(String instruction, bool isBn) {
    if (isBn) {
      const labels = {
        'before': 'খাবার আগে',
        'after': 'খাবার পরে',
        'with': 'খাবারের সাথে',
      };
      return labels[instruction] ?? instruction;
    }
    const labels = {
      'before': 'Before Meal',
      'after': 'After Meal',
      'with': 'With Meal',
    };
    return labels[instruction] ?? instruction;
  }

  String _getFrequency(String freq, bool isBn) {
    if (isBn) {
      const labels = {
        'daily': 'প্রতিদিন',
        'weekly': 'সাপ্তাহিক',
        'custom': 'কাস্টম',
      };
      return labels[freq] ?? freq;
    }
    const labels = {'daily': 'Daily', 'weekly': 'Weekly', 'custom': 'Custom'};
    return labels[freq] ?? freq;
  }
}
