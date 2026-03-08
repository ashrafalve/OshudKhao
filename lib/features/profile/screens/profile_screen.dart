import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../models/profile_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isBn ? 'পরিবার প্রোফাইল' : 'Family Profiles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ProfileModel>('profiles').listenable(),
        builder: (context, Box<ProfileModel> box, _) {
          final profiles = box.values.toList();
          final activeId = provider.activeProfileId;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Active profile card
              if (profiles.isNotEmpty) ...[
                Text(
                  isBn ? 'সক্রিয় প্রোফাইল' : 'Active Profile',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              ...profiles.map(
                (profile) => _buildProfileCard(
                  context,
                  profile,
                  isActive:
                      profile.id == activeId ||
                      (activeId == null && profiles.first.id == profile.id),
                  isBn: isBn,
                  provider: provider,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _showAddProfileDialog(context, isBn),
                icon: const Icon(Icons.person_add_outlined),
                label: Text(
                  isBn ? 'পরিবারের সদস্য যোগ করুন' : 'Add Family Member',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
              const SizedBox(height: 32),
              // Emergency info
              _buildEmergencyCard(context, isBn, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    ProfileModel profile, {
    required bool isActive,
    required bool isBn,
    required AppProvider provider,
  }) {
    final relationIcon = _getRelationIcon(profile.relation);

    return GestureDetector(
      onTap: () => provider.setActiveProfile(profile.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (isActive ? AppColors.primary : Colors.grey).withValues(
                alpha: 0.15,
              ),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: isActive
                  ? Colors.white.withValues(alpha: 0.2)
                  : AppColors.primaryContainer,
              child: Text(
                profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.white : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_getRelationLabel(profile.relation, isBn)} • ${isBn ? "${profile.age} বছর" : "${profile.age} yrs"} • ${profile.bloodGroup}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isActive
                          ? Colors.white70
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (profile.emergencyContact.isNotEmpty)
                    Text(
                      '📞 ${profile.emergencyContact}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive ? Colors.white60 : AppColors.textHint,
                      ),
                    ),
                ],
              ),
            ),
            Column(
              children: [
                if (isActive)
                  const Icon(Icons.check_circle, color: Colors.white, size: 22),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: isActive ? Colors.white60 : AppColors.error,
                  ),
                  onPressed: () => _confirmDelete(context, profile, isBn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyCard(
    BuildContext context,
    bool isBn,
    AppProvider provider,
  ) {
    final profile = provider.getActiveProfile();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFEF5350)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emergency, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text(
                'Emergency Info',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (profile != null) ...[
            _emergencyRow(isBn ? 'নাম:' : 'Name:', profile.name),
            _emergencyRow(isBn ? 'বয়স:' : 'Age:', '${profile.age}'),
            _emergencyRow(isBn ? 'রক্ত:' : 'Blood:', profile.bloodGroup),
            if (profile.emergencyContact.isNotEmpty) ...[
              _emergencyRow(
                isBn ? 'জরুরি:' : 'Emergency:',
                profile.emergencyContact,
              ),
              if (profile.emergencyContactName?.isNotEmpty ?? false)
                _emergencyRow(
                  isBn ? 'যোগাযোগ:' : 'Contact:',
                  profile.emergencyContactName!,
                ),
            ],
          ] else
            Text(
              isBn ? 'প্রোফাইল তৈরি করুন' : 'Create a profile to show info',
              style: const TextStyle(color: Colors.white70),
            ),
        ],
      ),
    );
  }

  Widget _emergencyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddProfileDialog(BuildContext context, bool isBn) {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final contactController = TextEditingController();
    String relation = 'self';
    String bloodGroup = 'B+';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isBn ? 'সদস্য যোগ করুন' : 'Add Family Member'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: isBn ? 'নাম' : 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: isBn ? 'বয়স' : 'Age'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: relation,
                decoration: InputDecoration(
                  labelText: isBn ? 'সম্পর্ক' : 'Relation',
                ),
                items: ['self', 'spouse', 'parent', 'child', 'sibling', 'other']
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(_getRelationLabel(r, isBn)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setDialogState(() => relation = v ?? 'self'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: bloodGroup,
                decoration: InputDecoration(
                  labelText: isBn ? 'রক্ত' : 'Blood Group',
                ),
                items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                    .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                    .toList(),
                onChanged: (v) => setDialogState(() => bloodGroup = v ?? 'B+'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contactController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: isBn ? 'জরুরি নম্বর' : 'Emergency Contact',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isBn ? 'বাতিল' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final profile = ProfileModel(
                  id: const Uuid().v4(),
                  name: nameController.text.trim(),
                  age: int.tryParse(ageController.text.trim()) ?? 0,
                  relation: relation,
                  bloodGroup: bloodGroup,
                  emergencyContact: contactController.text.trim(),
                  isActive: false,
                );
                Hive.box<ProfileModel>('profiles').put(profile.id, profile);
                Navigator.pop(ctx);
              },
              child: Text(isBn ? 'যোগ করুন' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProfileModel profile, bool isBn) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBn ? 'প্রোফাইল মুছুন' : 'Delete Profile'),
        content: Text(
          isBn
              ? '${profile.name} এর প্রোফাইল মুছে ফেলবেন?'
              : 'Delete ${profile.name}\'s profile?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBn ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              profile.delete();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(isBn ? 'মুছুন' : 'Delete'),
          ),
        ],
      ),
    );
  }

  IconData _getRelationIcon(String relation) {
    switch (relation) {
      case 'self':
        return Icons.person;
      case 'spouse':
        return Icons.favorite;
      case 'parent':
        return Icons.elderly;
      case 'child':
        return Icons.child_care;
      case 'sibling':
        return Icons.people;
      default:
        return Icons.person_outline;
    }
  }

  String _getRelationLabel(String relation, bool isBn) {
    if (isBn) {
      const labels = {
        'self': 'নিজে',
        'spouse': 'স্বামী/স্ত্রী',
        'parent': 'মা/বাবা',
        'child': 'সন্তান',
        'sibling': 'ভাই/বোন',
        'other': 'অন্যান্য',
      };
      return labels[relation] ?? relation;
    }
    const labels = {
      'self': 'Self',
      'spouse': 'Spouse',
      'parent': 'Parent',
      'child': 'Child',
      'sibling': 'Sibling',
      'other': 'Other',
    };
    return labels[relation] ?? relation;
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBn = provider.isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(isBn ? 'সেটিংস' : 'Settings')),
      body: ListView(
        children: [
          _buildSection(isBn ? 'ভাষা' : 'Language', [
            ListTile(
              leading: const Text('🌐', style: TextStyle(fontSize: 22)),
              title: Text(isBn ? 'ভাষা' : 'Language'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLangChip('EN', !isBn, () => provider.setLanguage('en')),
                  const SizedBox(width: 8),
                  _buildLangChip('বাং', isBn, () => provider.setLanguage('bn')),
                ],
              ),
            ),
          ]),
          _buildSection(isBn ? 'উপস্থাপনা' : 'Appearance', [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(isBn ? 'ডার্ক থিম' : 'Dark Theme'),
              value: provider.isDarkTheme,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => provider.toggleTheme(v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.format_size),
              title: Text(isBn ? 'বড় ফন্ট' : 'Large Font'),
              subtitle: Text(isBn ? 'বয়স্কদের জন্য' : 'For elderly users'),
              value: provider.isLargeFont,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => provider.toggleLargeFont(v),
            ),
          ]),
          _buildSection(isBn ? 'বিজ্ঞপ্তি' : 'Notifications', [
            SwitchListTile(
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(isBn ? 'শব্দ' : 'Sound'),
              value: provider.notificationSound,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => provider.toggleNotificationSound(v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.vibration),
              title: Text(isBn ? 'কম্পন' : 'Vibration'),
              value: provider.notificationVibration,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => provider.toggleNotificationVibration(v),
            ),
          ]),
          _buildSection(isBn ? 'ডেটা' : 'Data', [
            ListTile(
              leading: const Icon(
                Icons.backup_outlined,
                color: AppColors.primary,
              ),
              title: Text(isBn ? 'ব্যাকআপ করুন' : 'Backup Data'),
              subtitle: Text(
                isBn ? 'JSON ফাইল হিসেবে রফতানি' : 'Export as JSON file',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isBn ? 'শীঘ্রই আসছে' : 'Coming soon'),
                  behavior: SnackBarBehavior.floating,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.restore, color: AppColors.info),
              title: Text(isBn ? 'পুনরুদ্ধার' : 'Restore Data'),
              subtitle: Text(
                isBn ? 'JSON থেকে আমদানি' : 'Import from JSON file',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isBn ? 'শীঘ্রই আসছে' : 'Coming soon'),
                  behavior: SnackBarBehavior.floating,
                ),
              ),
            ),
          ]),
          _buildSection(isBn ? 'সম্পর্কে' : 'About', [
            ListTile(
              leading: const Text('💊', style: TextStyle(fontSize: 22)),
              title: const Text('OshudhKhao | অষুধ খাও'),
              subtitle: const Text('Version 1.0.0 | Offline-first'),
            ),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          color: Colors.white,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildLangChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
