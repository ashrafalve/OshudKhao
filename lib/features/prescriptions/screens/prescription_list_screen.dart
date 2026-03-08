import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../core/utils/date_helper.dart';
import '../models/prescription_model.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class PrescriptionListScreen extends StatelessWidget {
  const PrescriptionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(isBn ? 'প্রেসক্রিপশন' : 'Prescriptions')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<PrescriptionModel>(
          'prescriptions',
        ).listenable(),
        builder: (context, Box<PrescriptionModel> box, _) {
          final profileId = context.read<AppProvider>().activeProfileId;
          final prescriptions =
              box.values
                  .where((p) => profileId == null || p.profileId == profileId)
                  .toList()
                ..sort((a, b) => b.date.compareTo(a.date));

          if (prescriptions.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.document_scanner_outlined,
              title: isBn ? 'কোনো প্রেসক্রিপশন নেই' : 'No prescriptions yet',
              subtitle: isBn
                  ? 'স্ক্যান করুন বা ম্যানুয়ালি যোগ করুন'
                  : 'Scan or manually add a prescription',
              actionText: isBn ? 'প্রেসক্রিপশন যোগ' : 'Add Prescription',
              onAction: () => _showAddPrescription(context, isBn),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: prescriptions.length,
            itemBuilder: (context, i) {
              final p = prescriptions[i];
              return _buildPrescriptionCard(context, p, isBn);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPrescription(context, isBn),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPrescriptionCard(
    BuildContext context,
    PrescriptionModel p,
    bool isBn,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.document_scanner,
                    color: AppColors.info,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.doctorName.isNotEmpty
                            ? 'Dr. ${p.doctorName}'
                            : (isBn ? 'ডাক্তার অজানা' : 'Unknown Doctor'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (p.hospitalName.isNotEmpty)
                        Text(
                          p.hospitalName,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      Text(
                        DateHelper.formatDate(p.date, bangla: isBn),
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  onPressed: () => _confirmDelete(context, p, isBn),
                ),
              ],
            ),
          ),
          // Image thumbnails
          if (p.imagePaths.isNotEmpty)
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                itemCount: p.imagePaths.length,
                itemBuilder: (context, i) {
                  return GestureDetector(
                    onTap: () => _openImageViewer(context, p.imagePaths, i),
                    child: Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: File(p.imagePaths[i]).existsSync()
                            ? Image.file(
                                File(p.imagePaths[i]),
                                fit: BoxFit.cover,
                              )
                            : const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          if (p.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  const Icon(Icons.notes, size: 14, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.notes,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _openImageViewer(BuildContext context, List<String> paths, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PhotoViewGallery.builder(
            itemCount: paths.length,
            builder: (context, i) {
              return PhotoViewGalleryPageOptions(
                imageProvider: FileImage(File(paths[i])),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
              );
            },
            pageController: PageController(initialPage: index),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PrescriptionModel p, bool isBn) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBn ? 'প্রেসক্রিপশন মুছুন' : 'Delete Prescription'),
        content: Text(
          isBn
              ? 'এটি মুছে ফেলবেন? এই কাজ পূর্বাবস্থায় আনা যাবে না।'
              : 'Delete this prescription? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBn ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              p.delete();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(isBn ? 'মুছুন' : 'Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddPrescription(BuildContext context, bool isBn) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddPrescriptionScreen()),
    );
  }
}

class AddPrescriptionScreen extends StatefulWidget {
  const AddPrescriptionScreen({super.key});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _doctorController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final List<String> _imagePaths = [];
  bool _isSaving = false;

  final _picker = ImagePicker();

  @override
  void dispose() {
    _doctorController.dispose();
    _hospitalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked == null) return;

      final dir = await getApplicationDocumentsDirectory();
      final prescDir = Directory('${dir.path}/prescriptions');
      await prescDir.create(recursive: true);
      final fileName = '${const Uuid().v4()}.jpg';
      final savedFile = await File(
        picked.path,
      ).copy('${prescDir.path}/$fileName');

      setState(() => _imagePaths.add(savedFile.path));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
      }
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final provider = context.read<AppProvider>();

    final p = PrescriptionModel(
      id: const Uuid().v4(),
      doctorName: _doctorController.text.trim(),
      hospitalName: _hospitalController.text.trim(),
      date: _selectedDate,
      imagePaths: _imagePaths,
      notes: _notesController.text.trim(),
      linkedMedicineIds: [],
      profileId: provider.activeProfileId,
    );

    await Hive.box<PrescriptionModel>('prescriptions').put(p.id, p);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.isBangla ? 'প্রেসক্রিপশন সংরক্ষিত' : 'Prescription saved',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isBn ? 'প্রেসক্রিপশন যোগ' : 'Add Prescription'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              isBn ? 'সংরক্ষণ' : 'Save',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo capture buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? 'ছবি যোগ করুন' : 'Add Photos',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: Text(isBn ? 'ক্যামেরা' : 'Camera'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: Text(isBn ? 'গ্যালারি' : 'Gallery'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.info,
                          side: const BorderSide(color: AppColors.info),
                        ),
                      ),
                    ),
                  ],
                ),
                // Preview thumbnails
                if (_imagePaths.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _imagePaths.length,
                      itemBuilder: (context, i) {
                        return Stack(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  File(_imagePaths[i]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 8,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _imagePaths.removeAt(i)),
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: AppColors.error,
                                  child: Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Info fields
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _doctorController,
                  decoration: InputDecoration(
                    labelText: isBn ? 'ডাক্তারের নাম' : 'Doctor Name',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _hospitalController,
                  decoration: InputDecoration(
                    labelText: isBn
                        ? 'হাসপাতাল / ক্লিনিক'
                        : 'Hospital / Clinic',
                    prefixIcon: const Icon(Icons.local_hospital_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DateHelper.formatDate(_selectedDate, bangla: isBn),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: isBn ? 'নোট' : 'Notes',
                    prefixIcon: const Icon(Icons.notes_outlined),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
            ),
            child: _isSaving
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(isBn ? 'প্রেসক্রিপশন সংরক্ষণ' : 'Save Prescription'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
