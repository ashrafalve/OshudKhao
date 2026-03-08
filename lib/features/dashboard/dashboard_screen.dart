import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_strings_bn.dart';
import '../../core/providers/app_provider.dart';
import '../../core/utils/date_helper.dart';
import '../../features/medicines/models/medicine_model.dart';
import '../../features/reminders/models/dose_log_model.dart';
import '../../features/profile/models/profile_model.dart';
import '../medicines/screens/medicine_list_screen.dart';
import '../medicines/screens/add_medicine_screen.dart';
import '../prescriptions/screens/prescription_list_screen.dart';
import '../stock/screens/stock_screen.dart';
import '../pharmacy/screens/pharmacy_screen.dart';
import '../profile/screens/profile_screen.dart';
import 'package:uuid/uuid.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const _DashboardHome(),
    const MedicineListScreen(),
    const PrescriptionListScreen(),
    const StockScreen(),
    const PharmacyScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: isBn ? 'হোম' : 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.medication_outlined),
              activeIcon: const Icon(Icons.medication),
              label: isBn ? 'ওষুধ' : 'Medicines',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.document_scanner_outlined),
              activeIcon: const Icon(Icons.document_scanner),
              label: isBn ? 'প্রেসক্রিপশন' : 'Prescriptions',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.inventory_2_outlined),
              activeIcon: const Icon(Icons.inventory_2),
              label: isBn ? 'স্টক' : 'Stock',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.local_pharmacy_outlined),
              activeIcon: const Icon(Icons.local_pharmacy),
              label: isBn ? 'ফার্মেসি' : 'Pharmacy',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  const _DashboardHome();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ValueListenableBuilder(
        valueListenable: Hive.box<MedicineModel>('medicines').listenable(),
        builder: (context, Box<MedicineModel> medicineBox, _) {
          return ValueListenableBuilder(
            valueListenable: Hive.box<DoseLogModel>('dose_logs').listenable(),
            builder: (context, Box<DoseLogModel> doseBox, _) {
              final activeProfileId = provider.activeProfileId;
              final medicines = medicineBox.values
                  .where(
                    (m) =>
                        m.isActive &&
                        (activeProfileId == null ||
                            m.profileId == activeProfileId),
                  )
                  .toList();

              final scheduledToday = medicines
                  .where((m) => m.isScheduledToday)
                  .toList();

              final today = DateTime.now();
              final todayLogs = doseBox.values
                  .where(
                    (log) =>
                        DateHelper.isSameDay(log.scheduledTime, today) &&
                        (activeProfileId == null ||
                            log.profileId == activeProfileId),
                  )
                  .toList();

              final missedCount = todayLogs
                  .where((log) => log.status == 'missed')
                  .length;

              final lowStockCount = medicines.where((m) => m.isLowStock).length;

              final upcomingDoses = <Map<String, dynamic>>[];
              for (final med in scheduledToday) {
                for (final time in med.times) {
                  if (DateHelper.isUpcomingInNextNHours(time, 2)) {
                    upcomingDoses.add({'medicine': med, 'time': time});
                  }
                }
              }

              final profile = provider.getActiveProfile();

              return CustomScrollView(
                slivers: [
                  _buildAppBar(context, profile, isBn, provider),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Stats row
                        _buildStatsRow(
                          context,
                          total: medicines.length,
                          lowStock: lowStockCount,
                          missed: missedCount,
                          isBn: isBn,
                        ),
                        const SizedBox(height: 20),
                        // Quick actions
                        _buildQuickActions(context, isBn),
                        const SizedBox(height: 20),
                        // Upcoming doses
                        if (upcomingDoses.isNotEmpty) ...[
                          _buildSectionHeader(
                            isBn ? 'আগামী ২ ঘন্টায়' : 'Upcoming in 2 Hours',
                            Icons.alarm,
                            color: AppColors.accent,
                          ),
                          const SizedBox(height: 12),
                          ...upcomingDoses.map(
                            (d) => _buildUpcomingDoseCard(
                              context,
                              d['medicine'] as MedicineModel,
                              d['time'] as String,
                              isBn,
                              doseBox,
                              provider,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        // Today's schedule
                        _buildSectionHeader(
                          isBn ? 'আজকের সময়সূচি' : "Today's Schedule",
                          Icons.today,
                        ),
                        const SizedBox(height: 12),
                        if (scheduledToday.isEmpty)
                          _buildEmptySchedule(isBn)
                        else
                          ...scheduledToday
                              .expand(
                                (med) => med.times.map(
                                  (time) => _buildScheduleCard(
                                    context,
                                    med,
                                    time,
                                    isBn,
                                    doseBox,
                                    provider,
                                  ),
                                ),
                              )
                              .toList()
                            ..sort((a, b) {
                              // Already sorted by time below
                              return 0;
                            }),
                        const SizedBox(height: 80),
                      ]),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(isBn ? 'ওষুধ যোগ' : 'Add Medicine'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  SliverAppBar _buildAppBar(
    BuildContext context,
    ProfileModel? profile,
    bool isBn,
    AppProvider provider,
  ) {
    final greeting = DateHelper.getGreeting(bangla: isBn);
    final dateStr = DateHelper.getTodayString(bangla: isBn);
    final name = profile?.name ?? (isBn ? 'বন্ধু' : 'Friend');

    return SliverAppBar(
      expandedHeight: 160,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.primaryGradient,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting,',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.person_outline,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        title: Text(
          isBn ? 'অষুধ খাও' : 'OshudhKhao',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    BuildContext context, {
    required int total,
    required int lowStock,
    required int missed,
    required bool isBn,
  }) {
    return Row(
      children: [
        _buildStatCard(
          context,
          value: total.toString(),
          label: isBn ? 'মোট ওষুধ' : 'Total',
          icon: Icons.medication,
          color: AppColors.primary,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          context,
          value: lowStock.toString(),
          label: isBn ? 'কম স্টক' : 'Low Stock',
          icon: Icons.warning_amber,
          color: AppColors.warning,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          context,
          value: missed.toString(),
          label: isBn ? 'মিস হয়েছে' : 'Missed',
          icon: Icons.cancel_outlined,
          color: AppColors.error,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isBn) {
    return Row(
      children: [
        _buildQuickActionButton(
          context,
          icon: Icons.add_circle,
          label: isBn ? 'ওষুধ যোগ' : 'Add Medicine',
          color: AppColors.primary,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
          ),
        ),
        const SizedBox(width: 10),
        _buildQuickActionButton(
          context,
          icon: Icons.document_scanner,
          label: isBn ? 'প্রেসক্রিপশন' : 'Prescription',
          color: AppColors.info,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PrescriptionListScreen()),
          ),
        ),
        const SizedBox(width: 10),
        _buildQuickActionButton(
          context,
          icon: Icons.bar_chart,
          label: isBn ? 'রিপোর্ট' : 'Reports',
          color: AppColors.accent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReportsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    IconData icon, {
    Color color = AppColors.primary,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingDoseCard(
    BuildContext context,
    MedicineModel med,
    String time,
    bool isBn,
    Box<DoseLogModel> doseBox,
    AppProvider provider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.accentGradient),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('⏰', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? (med.nameBn ?? med.name) : med.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${med.dosage} • ${DateHelper.formatTime(time, bangla: isBn)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          _buildMarkButton(
            context,
            med,
            time,
            isBn,
            doseBox,
            provider,
            compact: true,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(
    BuildContext context,
    MedicineModel med,
    String time,
    bool isBn,
    Box<DoseLogModel> doseBox,
    AppProvider provider,
  ) {
    final logId = '${med.id}_${_todayDateStr()}_$time';
    final log = doseBox.get(logId);
    final status = log?.status ?? 'pending';

    Color typeColor = _getMedicineTypeColor(med.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: typeColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border(left: BorderSide(color: typeColor, width: 4)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                _getMedicineTypeEmoji(med.type),
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? (med.nameBn ?? med.name) : med.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${med.dosage} • ${DateHelper.formatTime(time, bangla: isBn)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusChip(status, isBn),
              ],
            ),
          ),
          if (status == 'pending')
            _buildMarkButton(context, med, time, isBn, doseBox, provider),
        ],
      ),
    );
  }

  Widget _buildMarkButton(
    BuildContext context,
    MedicineModel med,
    String time,
    bool isBn,
    Box<DoseLogModel> doseBox,
    AppProvider provider, {
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: () =>
          _showMarkDoseDialog(context, med, time, isBn, doseBox, provider),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: compact ? Colors.white : AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isBn ? 'মার্ক' : 'Mark',
          style: TextStyle(
            color: compact ? AppColors.primary : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showMarkDoseDialog(
    BuildContext context,
    MedicineModel med,
    String time,
    bool isBn,
    Box<DoseLogModel> doseBox,
    AppProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isBn ? (med.nameBn ?? med.name) : med.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              '${med.dosage} • ${DateHelper.formatTime(time, bangla: isBn)}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _buildDoseAction(
              context,
              icon: Icons.check_circle,
              label: isBn ? '✅ খেয়েছি' : '✅ Mark as Taken',
              color: AppColors.success,
              onTap: () {
                _logDose(med, time, 'taken', doseBox, provider);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBn
                          ? 'ওষুধ খেয়েছি হিসেবে চিহ্নিত'
                          : 'Dose marked as taken',
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildDoseAction(
              context,
              icon: Icons.skip_next,
              label: isBn ? '⏭ এড়িয়ে গেছি' : '⏭ Skip Dose',
              color: AppColors.warning,
              onTap: () {
                _logDose(med, time, 'skipped', doseBox, provider);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),
            _buildDoseAction(
              context,
              icon: Icons.cancel_outlined,
              label: isBn ? '❌ মিস হয়েছে' : '❌ Mark as Missed',
              color: AppColors.error,
              onTap: () {
                _logDose(med, time, 'missed', doseBox, provider);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildDoseAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.12),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  void _logDose(
    MedicineModel med,
    String time,
    String status,
    Box<DoseLogModel> doseBox,
    AppProvider provider,
  ) {
    final today = DateTime.now();
    final parts = time.split(':');
    final scheduledTime = DateTime(
      today.year,
      today.month,
      today.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    final logId = '${med.id}_${_todayDateStr()}_$time';
    final log = DoseLogModel(
      id: logId,
      medicineId: med.id,
      scheduledTime: scheduledTime,
      takenTime: status == 'taken' ? DateTime.now() : null,
      status: status,
      profileId: provider.activeProfileId,
      medicineName: med.name,
    );
    doseBox.put(logId, log);

    // Deduct stock if taken
    if (status == 'taken' && med.stockCount > 0) {
      med.stockCount -= 1;
      med.save();
    }
  }

  Widget _buildStatusChip(String status, bool isBn) {
    Color color;
    String label;
    switch (status) {
      case 'taken':
        color = AppColors.success;
        label = isBn ? '✅ খেয়েছি' : '✅ Taken';
        break;
      case 'missed':
        color = AppColors.error;
        label = isBn ? '❌ মিস' : '❌ Missed';
        break;
      case 'skipped':
        color = AppColors.warning;
        label = isBn ? '⏭ এড়ানো' : '⏭ Skipped';
        break;
      default:
        color = AppColors.textHint;
        label = isBn ? '⏳ অপেক্ষা' : '⏳ Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptySchedule(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            isBn ? 'আজকের সব ওষুধ শেষ!' : 'No medicines scheduled today!',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBn
                ? 'ওষুধ যোগ করুন বাটনে চাপুন'
                : 'Tap the + button to add medicines',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  String _todayDateStr() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  }

  Color _getMedicineTypeColor(String type) {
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

  String _getMedicineTypeEmoji(String type) {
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
}

// Placeholder for reports screen
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;
    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'রিপোর্ট' : 'Reports')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              isBn ? 'রিপোর্ট শীঘ্রই আসছে' : 'Reports coming soon',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}
