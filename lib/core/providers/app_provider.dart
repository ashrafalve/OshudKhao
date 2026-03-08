import 'package:flutter/material.dart';
import '../../features/medicines/models/medicine_model.dart';
import '../../features/reminders/models/dose_log_model.dart';
import '../../features/prescriptions/models/prescription_model.dart';
import '../../features/stock/models/stock_model.dart';
import '../../features/profile/models/profile_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Central app state provider for settings (language, theme, profile)
class AppProvider extends ChangeNotifier {
  static const String _settingsBox = 'settings';

  String _language = 'en';
  bool _isDarkTheme = false;
  bool _isLargeFont = false;
  bool _notificationSound = true;
  bool _notificationVibration = true;
  String? _activeProfileId;

  String get language => _language;
  bool get isBangla => _language == 'bn';
  bool get isDarkTheme => _isDarkTheme;
  bool get isLargeFont => _isLargeFont;
  bool get notificationSound => _notificationSound;
  bool get notificationVibration => _notificationVibration;
  String? get activeProfileId => _activeProfileId;

  AppProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    final box = Hive.box(_settingsBox);
    _language = box.get('language', defaultValue: 'en') as String;
    _isDarkTheme = box.get('dark_theme', defaultValue: false) as bool;
    _isLargeFont = box.get('large_font', defaultValue: false) as bool;
    _notificationSound =
        box.get('notification_sound', defaultValue: true) as bool;
    _notificationVibration =
        box.get('notification_vibrate', defaultValue: true) as bool;
    _activeProfileId = box.get('active_profile_id') as String?;
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await Hive.box(_settingsBox).put('language', lang);
    notifyListeners();
  }

  Future<void> toggleTheme(bool dark) async {
    _isDarkTheme = dark;
    await Hive.box(_settingsBox).put('dark_theme', dark);
    notifyListeners();
  }

  Future<void> toggleLargeFont(bool large) async {
    _isLargeFont = large;
    await Hive.box(_settingsBox).put('large_font', large);
    notifyListeners();
  }

  Future<void> toggleNotificationSound(bool enabled) async {
    _notificationSound = enabled;
    await Hive.box(_settingsBox).put('notification_sound', enabled);
    notifyListeners();
  }

  Future<void> toggleNotificationVibration(bool enabled) async {
    _notificationVibration = enabled;
    await Hive.box(_settingsBox).put('notification_vibrate', enabled);
    notifyListeners();
  }

  Future<void> setActiveProfile(String? profileId) async {
    _activeProfileId = profileId;
    await Hive.box(_settingsBox).put('active_profile_id', profileId);
    notifyListeners();
  }

  bool get isFirstLaunch {
    return Hive.box(_settingsBox).get('onboarded', defaultValue: false) ==
        false;
  }

  Future<void> completeOnboarding() async {
    await Hive.box(_settingsBox).put('onboarded', true);
  }

  // Medicines helper
  List<MedicineModel> getMedicinesForActiveProfile() {
    final box = Hive.box<MedicineModel>('medicines');
    return box.values
        .where(
          (m) => _activeProfileId == null || m.profileId == _activeProfileId,
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<DoseLogModel> getTodayDoseLogs() {
    final box = Hive.box<DoseLogModel>('dose_logs');
    final today = DateTime.now();
    return box.values.where((log) {
      return log.scheduledTime.year == today.year &&
          log.scheduledTime.month == today.month &&
          log.scheduledTime.day == today.day &&
          (_activeProfileId == null || log.profileId == _activeProfileId);
    }).toList();
  }

  List<ProfileModel> getAllProfiles() {
    final box = Hive.box<ProfileModel>('profiles');
    return box.values.toList();
  }

  ProfileModel? getActiveProfile() {
    if (_activeProfileId == null) {
      final profiles = getAllProfiles();
      if (profiles.isEmpty) return null;
      return profiles.first;
    }
    final box = Hive.box<ProfileModel>('profiles');
    return box.get(_activeProfileId);
  }
}
