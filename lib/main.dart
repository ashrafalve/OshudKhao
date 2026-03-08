import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz_lib;

import 'core/constants/app_theme.dart';
import 'core/providers/app_provider.dart';
import 'core/utils/notification_service.dart';
import 'features/medicines/models/medicine_model.dart';
import 'features/reminders/models/dose_log_model.dart';
import 'features/prescriptions/models/prescription_model.dart';
import 'features/stock/models/stock_model.dart';
import 'features/profile/models/profile_model.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(MedicineModelAdapter());
  Hive.registerAdapter(DoseLogModelAdapter());
  Hive.registerAdapter(PrescriptionModelAdapter());
  Hive.registerAdapter(StockModelAdapter());
  Hive.registerAdapter(ProfileModelAdapter());

  // Open boxes
  await Hive.openBox<MedicineModel>('medicines');
  await Hive.openBox<DoseLogModel>('dose_logs');
  await Hive.openBox<PrescriptionModel>('prescriptions');
  await Hive.openBox<StockModel>('stocks');
  await Hive.openBox<ProfileModel>('profiles');
  await Hive.openBox('settings');

  // Initialize timezone
  tz.initializeTimeZones();
  try {
    tz_lib.setLocalLocation(tz_lib.getLocation('Asia/Dhaka'));
  } catch (_) {}

  // Initialize notifications
  await NotificationService().initialize();

  // Reschedule all active medicine notifications
  await NotificationService().rescheduleAll();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const OshudhKhaoApp(),
    ),
  );
}
