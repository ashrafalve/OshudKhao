import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:hive/hive.dart';
import '../../features/medicines/models/medicine_model.dart';
import '../../features/reminders/models/dose_log_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
    );

    // Create notification channel
    const channel = AndroidNotificationChannel(
      'medicine_reminders',
      'Medicine Reminders',
      description: 'Reminders to take your medicine on time',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap — log dose as taken
    final payload = response.payload;
    if (payload != null) {
      _markDoseTakenFromPayload(payload);
    }
  }

  @pragma('vm:entry-point')
  static void _onBackgroundNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      _markDoseTakenFromPayload(payload);
    }
  }

  static void _markDoseTakenFromPayload(String payload) {
    // payload format: "medicineId|scheduledTime"
    try {
      final parts = payload.split('|');
      if (parts.length < 2) return;
      final medicineId = parts[0];
      final scheduledTime = DateTime.parse(parts[1]);
      final box = Hive.box<DoseLogModel>('dose_logs');
      final existing = box.values.where(
        (d) =>
            d.medicineId == medicineId &&
            d.scheduledTime.difference(scheduledTime).abs().inMinutes < 5,
      );
      if (existing.isEmpty) {
        final log = DoseLogModel(
          id: '${medicineId}_${scheduledTime.millisecondsSinceEpoch}',
          medicineId: medicineId,
          scheduledTime: scheduledTime,
          takenTime: DateTime.now(),
          status: 'taken',
        );
        box.put(log.id, log);
      }
    } catch (_) {}
  }

  Future<void> scheduleRepeatingNotification(MedicineModel medicine) async {
    if (!medicine.isActive) return;

    final settingsBox = Hive.box('settings');
    final isBangla = settingsBox.get('language', defaultValue: 'en') == 'bn';
    final soundEnabled =
        settingsBox.get('notification_sound', defaultValue: true) as bool;
    final vibrationEnabled =
        settingsBox.get('notification_vibrate', defaultValue: true) as bool;

    final androidDetails = AndroidNotificationDetails(
      'medicine_reminders',
      'Medicine Reminders',
      channelDescription: 'Reminders to take your medicine',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: vibrationEnabled,
      playSound: soundEnabled,
      styleInformation: const BigTextStyleInformation(''),
      actions: [
        const AndroidNotificationAction(
          'taken',
          '✅ Mark as Taken',
          showsUserInterface: true,
        ),
        const AndroidNotificationAction(
          'skip',
          '⏭ Skip',
          showsUserInterface: false,
        ),
      ],
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    for (int i = 0; i < medicine.times.length; i++) {
      final timeStr = medicine.times[i];
      final parts = timeStr.split(':');
      if (parts.length < 2) continue;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;

      final notifId = _generateNotifId(medicine.id, i);

      final String title = isBangla
          ? '💊 ${medicine.nameBn ?? medicine.name} খাওয়ার সময়'
          : '💊 Time for ${medicine.name}';

      final String body = isBangla
          ? '${medicine.dosage} - ${_getMealInstructionBn(medicine.mealInstruction)}'
          : '${medicine.dosage} - ${_getMealInstruction(medicine.mealInstruction)}';

      if (medicine.frequency == 'daily') {
        final scheduled = _nextInstanceOfTime(hour, minute);
        await _notifications.zonedSchedule(
          notifId,
          title,
          body,
          scheduled,
          details,
          payload: '${medicine.id}|${scheduled.toLocal().toIso8601String()}',
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } else if (medicine.frequency == 'weekly') {
        for (final day in medicine.weekDays) {
          final dayNotifId = notifId + day * 100;
          final scheduled = _nextInstanceOfWeekdayTime(day, hour, minute);
          await _notifications.zonedSchedule(
            dayNotifId,
            title,
            body,
            scheduled,
            details,
            payload: '${medicine.id}|${scheduled.toLocal().toIso8601String()}',
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    }
  }

  Future<void> cancelNotification(String medicineId) async {
    // Cancel up to 30 notifications per medicine (10 times x weekdays)
    for (int i = 0; i < 10; i++) {
      final baseId = _generateNotifId(medicineId, i);
      await _notifications.cancel(baseId);
      for (int day = 1; day <= 7; day++) {
        await _notifications.cancel(baseId + day * 100);
      }
    }
  }

  Future<void> rescheduleAll() async {
    await _notifications.cancelAll();
    if (!Hive.isBoxOpen('medicines')) return;
    final box = Hive.box<MedicineModel>('medicines');
    for (final medicine in box.values) {
      if (medicine.isActive) {
        await scheduleRepeatingNotification(medicine);
      }
    }
  }

  Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medicine_reminders',
        'Medicine Reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _notifications.show(99999, title, body, details);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, int hour, int minute) {
    tz.TZDateTime scheduled = _nextInstanceOfTime(hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  int _generateNotifId(String medicineId, int index) {
    return (medicineId.hashCode.abs() % 10000) * 10 + index;
  }

  String _getMealInstruction(String instruction) {
    switch (instruction) {
      case 'before':
        return 'Before meal';
      case 'after':
        return 'After meal';
      case 'with':
        return 'With meal';
      default:
        return instruction;
    }
  }

  String _getMealInstructionBn(String instruction) {
    switch (instruction) {
      case 'before':
        return 'খাবার আগে';
      case 'after':
        return 'খাবার পরে';
      case 'with':
        return 'খাবারের সাথে';
      default:
        return instruction;
    }
  }
}
