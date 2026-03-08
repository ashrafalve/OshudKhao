import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../models/medicine_model.dart';
import 'add_medicine_screen.dart';
import 'medicine_detail_screen.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/utils/date_helper.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isBn ? 'ওষুধসমূহ' : 'Medicines'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: isBn ? 'সক্রিয়' : 'Active'),
            Tab(text: isBn ? 'সব' : 'All'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: isBn ? 'ওষুধ খুঁজুন...' : 'Search medicines...',
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white30),
                ),
              ),
            ),
          ),
          // Tabs
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<MedicineModel>(
                'medicines',
              ).listenable(),
              builder: (context, Box<MedicineModel> box, _) {
                final profileId = provider.activeProfileId;
                var medicines = box.values
                    .where((m) => profileId == null || m.profileId == profileId)
                    .toList();

                if (_searchQuery.isNotEmpty) {
                  medicines = medicines
                      .where(
                        (m) =>
                            m.name.toLowerCase().contains(_searchQuery) ||
                            (m.nameBn?.contains(_searchQuery) ?? false),
                      )
                      .toList();
                }

                final active = medicines.where((m) => m.isActive).toList();
                final all = medicines;

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMedicineList(active, isBn, context, provider),
                    _buildMedicineList(all, isBn, context, provider),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMedicineList(
    List<MedicineModel> medicines,
    bool isBn,
    BuildContext context,
    AppProvider provider,
  ) {
    if (medicines.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.medication_outlined,
        title: isBn ? 'কোনো ওষুধ নেই' : 'No medicines yet',
        subtitle: isBn
            ? 'নিচের + বাটন চাপুন ওষুধ যোগ করতে'
            : 'Tap + to add your first medicine',
        actionText: isBn ? 'ওষুধ যোগ করুন' : 'Add Medicine',
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: medicines.length,
      itemBuilder: (context, index) {
        final med = medicines[index];
        return _buildMedicineCard(context, med, isBn);
      },
    );
  }

  Widget _buildMedicineCard(
    BuildContext context,
    MedicineModel med,
    bool isBn,
  ) {
    final typeColor = _getTypeColor(med.type);
    final typeEmoji = _getTypeEmoji(med.type);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MedicineDetailScreen(medicine: med)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: typeColor.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border(left: BorderSide(color: typeColor, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(typeEmoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isBn ? (med.nameBn ?? med.name) : med.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (med.isLowStock)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.warning_amber,
                                  size: 12,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  isBn ? 'কম স্টক' : 'Low',
                                  style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${med.dosage} • ${_getFrequency(med.frequency, isBn)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        ...med.times
                            .take(3)
                            .map(
                              (t) => Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: typeColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  DateHelper.formatTime(t, bangla: isBn),
                                  style: TextStyle(
                                    color: typeColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        if (med.times.length > 3)
                          Text(
                            '+${med.times.length - 3}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Stock indicator
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 13,
                          color: med.isLowStock
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBn
                              ? '${med.stockCount} টি বাকি'
                              : '${med.stockCount} remaining',
                          style: TextStyle(
                            color: med.isLowStock
                                ? AppColors.error
                                : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: med.isActive
                                ? AppColors.success.withValues(alpha: 0.12)
                                : AppColors.textHint.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            med.isActive
                                ? (isBn ? 'সক্রিয়' : 'Active')
                                : (isBn ? 'নিষ্ক্রিয়' : 'Inactive'),
                            style: TextStyle(
                              color: med.isActive
                                  ? AppColors.success
                                  : AppColors.textHint,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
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

  String _getFrequency(String freq, bool isBn) {
    switch (freq) {
      case 'daily':
        return isBn ? 'প্রতিদিন' : 'Daily';
      case 'weekly':
        return isBn ? 'সাপ্তাহিক' : 'Weekly';
      default:
        return isBn ? 'কাস্টম' : 'Custom';
    }
  }
}
