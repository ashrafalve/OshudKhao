import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../core/utils/notification_service.dart';
import '../models/medicine_model.dart';
import '../../prescriptions/models/prescription_model.dart';

class AddMedicineScreen extends StatefulWidget {
  final MedicineModel? medicine; // null = add, non-null = edit

  const AddMedicineScreen({super.key, this.medicine});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameBnController = TextEditingController();
  final _dosageController = TextEditingController();
  final _stockController = TextEditingController(text: '30');
  final _thresholdController = TextEditingController(text: '7');

  String _selectedType = 'tablet';
  String _selectedFrequency = 'daily';
  String _selectedMealInstruction = 'after';
  List<String> _selectedTimes = ['08:00'];
  List<int> _selectedWeekDays = [1, 2, 3, 4, 5, 6, 7];
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  String? _prescriptionId;
  bool _isSaving = false;

  final List<String> _medicineTypes = [
    'tablet',
    'capsule',
    'syrup',
    'injection',
    'drops',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.medicine != null) {
      final m = widget.medicine!;
      _nameController.text = m.name;
      _nameBnController.text = m.nameBn ?? '';
      _dosageController.text = m.dosage;
      _stockController.text = m.stockCount.toString();
      _thresholdController.text = m.lowStockThreshold.toString();
      _selectedType = m.type;
      _selectedFrequency = m.frequency;
      _selectedMealInstruction = m.mealInstruction;
      _selectedTimes = List.from(m.times);
      _selectedWeekDays = List.from(m.weekDays);
      _startDate = m.startDate;
      _endDate = m.endDate;
      _prescriptionId = m.prescriptionId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameBnController.dispose();
    _dosageController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTimes.isEmpty) {
      _showError(
        context.read<AppProvider>().isBangla
            ? 'অন্তত একটি সময় দিন'
            : 'Add at least one dose time',
      );
      return;
    }
    setState(() => _isSaving = true);

    final provider = context.read<AppProvider>();
    final box = Hive.box<MedicineModel>('medicines');

    final medicine = MedicineModel(
      id: widget.medicine?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      nameBn: _nameBnController.text.trim().isEmpty
          ? null
          : _nameBnController.text.trim(),
      type: _selectedType,
      dosage: _dosageController.text.trim(),
      times: _selectedTimes,
      frequency: _selectedFrequency,
      weekDays: _selectedFrequency == 'weekly' ? _selectedWeekDays : [],
      startDate: _startDate,
      endDate: _endDate,
      mealInstruction: _selectedMealInstruction,
      stockCount: int.tryParse(_stockController.text) ?? 30,
      lowStockThreshold: int.tryParse(_thresholdController.text) ?? 7,
      isActive: true,
      prescriptionId: _prescriptionId,
      color: _getTypeColor(_selectedType),
      profileId: provider.activeProfileId,
    );

    await box.put(medicine.id, medicine);

    // Schedule notifications
    await NotificationService().cancelNotification(medicine.id);
    await NotificationService().scheduleRepeatingNotification(medicine);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.isBangla
                ? 'ওষুধ সফলভাবে সংরক্ষিত হয়েছে'
                : 'Medicine saved successfully',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;
    final isEditing = widget.medicine != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing
              ? (isBn ? 'ওষুধ সম্পাদনা' : 'Edit Medicine')
              : (isBn ? 'ওষুধ যোগ করুন' : 'Add Medicine'),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              isBn ? 'সংরক্ষণ' : 'Save',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(isBn ? 'ওষুধের তথ্য' : 'Medicine Info', [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: isBn ? 'ওষুধের নাম *' : 'Medicine Name *',
                  prefixIcon: const Icon(Icons.medication_outlined),
                ),
                validator: (v) => (v?.isEmpty ?? true)
                    ? (isBn ? 'নাম আবশ্যক' : 'Name is required')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameBnController,
                decoration: InputDecoration(
                  labelText: isBn
                      ? 'ওষুধের নাম (বাংলা)'
                      : 'Medicine Name (Bangla)',
                  prefixIcon: const Icon(Icons.translate),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dosageController,
                decoration: InputDecoration(
                  labelText: isBn ? 'ডোজ *' : 'Dosage *',
                  hintText: isBn ? 'যেমন: ৫০০মিগ্রা' : 'e.g. 500mg, 5ml',
                  prefixIcon: const Icon(Icons.straighten),
                ),
                validator: (v) => (v?.isEmpty ?? true)
                    ? (isBn ? 'ডোজ আবশ্যক' : 'Dosage is required')
                    : null,
              ),
            ]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'ধরন' : 'Type', [_buildTypePicker(isBn)]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'খাওয়ার নির্দেশনা' : 'Meal Instruction', [
              _buildMealInstructionPicker(isBn),
            ]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'কতদিন পর পর' : 'Frequency', [
              _buildFrequencyPicker(isBn),
              if (_selectedFrequency == 'weekly') ...[
                const SizedBox(height: 12),
                _buildWeekdayPicker(isBn),
              ],
            ]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'সময়সূচি' : 'Dose Times', [
              _buildTimePicker(isBn),
            ]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'তারিখ' : 'Duration', [_buildDateRow(isBn)]),
            const SizedBox(height: 16),
            _buildSection(isBn ? 'স্টক ব্যবস্থাপনা' : 'Stock Management', [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: isBn ? 'বর্তমান স্টক' : 'Current Stock',
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _thresholdController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: isBn ? 'সতর্কতা সীমা' : 'Alert Threshold',
                        prefixIcon: const Icon(Icons.warning_amber_outlined),
                      ),
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 16),
            _buildSection(
              isBn ? 'প্রেসক্রিপশন সংযুক্ত করুন' : 'Link Prescription',
              [_buildPrescriptionLinker(isBn)],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      isEditing
                          ? (isBn ? 'পরিবর্তন সংরক্ষণ' : 'Save Changes')
                          : (isBn ? 'ওষুধ যোগ করুন' : 'Add Medicine'),
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTypePicker(bool isBn) {
    final typeData = {
      'tablet': {'emoji': '💊', 'label': isBn ? 'ট্যাবলেট' : 'Tablet'},
      'capsule': {'emoji': '🧪', 'label': isBn ? 'ক্যাপসুল' : 'Capsule'},
      'syrup': {'emoji': '🥄', 'label': isBn ? 'সিরাপ' : 'Syrup'},
      'injection': {'emoji': '💉', 'label': isBn ? 'ইনজেকশন' : 'Injection'},
      'drops': {'emoji': '💧', 'label': isBn ? 'ড্রপ' : 'Drops'},
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _medicineTypes.map((type) {
        final selected = _selectedType == type;
        final color = _getTypeColorObj(type);
        return GestureDetector(
          onTap: () => setState(() => _selectedType = type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : Colors.grey.shade200,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  typeData[type]!['emoji']!,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  typeData[type]!['label']!,
                  style: TextStyle(
                    fontSize: 11,
                    color: selected ? color : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMealInstructionPicker(bool isBn) {
    final options = [
      {'value': 'before', 'label': isBn ? '🍽 আগে' : '🍽 Before'},
      {'value': 'after', 'label': isBn ? '🍽 পরে' : '🍽 After'},
      {'value': 'with', 'label': isBn ? '🍽 সাথে' : '🍽 With'},
    ];
    return Row(
      children: options.map((opt) {
        final selected = _selectedMealInstruction == opt['value'];
        return Expanded(
          child: GestureDetector(
            onTap: () =>
                setState(() => _selectedMealInstruction = opt['value']!),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey.shade200,
                  width: 1.5,
                ),
              ),
              child: Text(
                opt['label']!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFrequencyPicker(bool isBn) {
    final options = [
      {'value': 'daily', 'label': isBn ? 'প্রতিদিন' : 'Daily'},
      {'value': 'weekly', 'label': isBn ? 'সাপ্তাহিক' : 'Weekly'},
      {'value': 'custom', 'label': isBn ? 'কাস্টম' : 'Custom'},
    ];
    return Row(
      children: options.map((opt) {
        final selected = _selectedFrequency == opt['value'];
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedFrequency = opt['value']!),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey.shade200,
                  width: 1.5,
                ),
              ),
              child: Text(
                opt['label']!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeekdayPicker(bool isBn) {
    final days = [
      isBn ? 'সোম' : 'Mon',
      isBn ? 'মঙ্গল' : 'Tue',
      isBn ? 'বুধ' : 'Wed',
      isBn ? 'বৃহঃ' : 'Thu',
      isBn ? 'শুক্র' : 'Fri',
      isBn ? 'শনি' : 'Sat',
      isBn ? 'রবি' : 'Sun',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(7, (i) {
        final dayNum = i + 1;
        final selected = _selectedWeekDays.contains(dayNum);
        return GestureDetector(
          onTap: () => setState(() {
            if (selected) {
              _selectedWeekDays.remove(dayNum);
            } else {
              _selectedWeekDays.add(dayNum);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                days[i],
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTimePicker(bool isBn) {
    return Column(
      children: [
        ..._selectedTimes.asMap().entries.map(
          (entry) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _pickTime(entry.key),
                  child: Text(
                    _formatTime24(entry.value),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () =>
                      setState(() => _selectedTimes.removeAt(entry.key)),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.error,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => _addTime(),
          icon: const Icon(Icons.add_circle_outline),
          label: Text(isBn ? '+ সময় যোগ করুন' : '+ Add Time'),
        ),
      ],
    );
  }

  Widget _buildDateRow(bool isBn) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _pickDate(isEnd: false),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBn ? 'শুরুর তারিখ' : 'Start Date',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => _pickDate(isEnd: true),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _endDate != null
                    ? AppColors.accent.withValues(alpha: 0.06)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _endDate != null
                      ? AppColors.accent.withValues(alpha: 0.2)
                      : Colors.grey.shade200,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBn ? 'শেষের তারিখ' : 'End Date',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _endDate != null
                        ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                        : (isBn ? 'সীমা নেই' : 'No limit'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _endDate != null
                          ? AppColors.accent
                          : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrescriptionLinker(bool isBn) {
    final prescriptions = Hive.box<PrescriptionModel>(
      'prescriptions',
    ).values.toList();

    if (prescriptions.isEmpty) {
      return Text(
        isBn
            ? 'কোনো প্রেসক্রিপশন নেই। প্রথমে প্রেসক্রিপশন যোগ করুন।'
            : 'No prescriptions yet. Add a prescription first.',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      );
    }

    return DropdownButtonFormField<String?>(
      initialValue: _prescriptionId,
      decoration: InputDecoration(
        labelText: isBn ? 'প্রেসক্রিপশন' : 'Prescription',
        prefixIcon: const Icon(Icons.document_scanner_outlined),
      ),
      items: [
        DropdownMenuItem(
          value: null,
          child: Text(isBn ? 'কোনোটি নয়' : 'None'),
        ),
        ...prescriptions.map(
          (p) => DropdownMenuItem(
            value: p.id,
            child: Text(
              p.doctorName.isNotEmpty ? 'Dr. ${p.doctorName}' : 'Prescription',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: (v) => setState(() => _prescriptionId = v),
    );
  }

  Future<void> _pickTime(int index) async {
    final parts = _selectedTimes[index].split(':');
    final initial = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        _selectedTimes[index] =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _selectedTimes.add(
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
        );
        _selectedTimes.sort();
      });
    }
  }

  Future<void> _pickDate({required bool isEnd}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isEnd ? (_endDate ?? DateTime.now()) : _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isEnd) {
          _endDate = picked;
        } else {
          _startDate = picked;
        }
      });
    }
  }

  String _formatTime24(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final period = hour < 12 ? 'AM' : 'PM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  Color _getTypeColorObj(String type) {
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

  String _getTypeColor(String type) {
    switch (type) {
      case 'tablet':
        return '#42A5F5';
      case 'capsule':
        return '#AB47BC';
      case 'syrup':
        return '#26A69A';
      case 'injection':
        return '#EF5350';
      case 'drops':
        return '#66BB6A';
      default:
        return '#00897B';
    }
  }
}
