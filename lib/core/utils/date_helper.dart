import 'package:intl/intl.dart';

class DateHelper {
  static String formatDate(DateTime date, {bool bangla = false}) {
    if (bangla) {
      final months = [
        'জানুয়ারি',
        'ফেব্রুয়ারি',
        'মার্চ',
        'এপ্রিল',
        'মে',
        'জুন',
        'জুলাই',
        'আগস্ট',
        'সেপ্টেম্বর',
        'অক্টোবর',
        'নভেম্বর',
        'ডিসেম্বর',
      ];
      final day = _toBanglaNumber(date.day);
      final month = months[date.month - 1];
      final year = _toBanglaNumber(date.year);
      return '$day $month, $year';
    }
    return DateFormat('d MMM, yyyy').format(date);
  }

  static String formatTime(String time24, {bool bangla = false}) {
    try {
      final parts = time24.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dt = DateTime(2000, 1, 1, hour, minute);
      final formatted = DateFormat('h:mm a').format(dt);
      if (bangla) {
        return _convertTimeToBangla(formatted);
      }
      return formatted;
    } catch (_) {
      return time24;
    }
  }

  static String formatDateTime(DateTime dt, {bool bangla = false}) {
    final dateStr = formatDate(dt, bangla: bangla);
    final timeStr = DateFormat('h:mm a').format(dt);
    return '$dateStr, $timeStr';
  }

  static String getGreeting({bool bangla = false}) {
    final hour = DateTime.now().hour;
    if (bangla) {
      if (hour < 12) return 'শুভ সকাল';
      if (hour < 17) return 'শুভ দুপুর';
      if (hour < 20) return 'শুভ সন্ধ্যা';
      return 'শুভ রাত';
    }
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 20) return 'Good Evening';
    return 'Good Night';
  }

  static String getTodayString({bool bangla = false}) {
    return formatDate(DateTime.now(), bangla: bangla);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime parseTime(String time24) {
    final parts = time24.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  static bool isUpcomingInNextNHours(String time24, int hours) {
    final scheduled = parseTime(time24);
    final now = DateTime.now();
    return scheduled.isAfter(now) &&
        scheduled.isBefore(now.add(Duration(hours: hours)));
  }

  static String _toBanglaNumber(int number) {
    const banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return number.toString().split('').map((d) {
      final digit = int.tryParse(d);
      return digit != null ? banglaDigits[digit] : d;
    }).join();
  }

  static String _convertTimeToBangla(String time) {
    String result = time;
    const enDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    for (int i = 0; i < enDigits.length; i++) {
      result = result.replaceAll(enDigits[i], bnDigits[i]);
    }
    result = result.replaceAll('AM', 'সকাল').replaceAll('PM', 'বিকেল');
    return result;
  }

  static String weekdayName(
    int weekday, {
    bool bangla = false,
    bool short = true,
  }) {
    if (bangla) {
      const names = {
        1: 'সোমবার',
        2: 'মঙ্গলবার',
        3: 'বুধবার',
        4: 'বৃহস্পতিবার',
        5: 'শুক্রবার',
        6: 'শনিবার',
        7: 'রবিবার',
      };
      const shortNames = {
        1: 'সোম',
        2: 'মঙ্গল',
        3: 'বুধ',
        4: 'বৃহঃ',
        5: 'শুক্র',
        6: 'শনি',
        7: 'রবি',
      };
      return short ? (shortNames[weekday] ?? '') : (names[weekday] ?? '');
    }
    const names = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };
    const shortNames = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    return short ? (shortNames[weekday] ?? '') : (names[weekday] ?? '');
  }

  static List<String> generateTimeSlots() {
    final slots = <String>[];
    for (int h = 6; h <= 23; h++) {
      for (int m = 0; m < 60; m += 30) {
        slots.add(
          '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
        );
      }
    }
    return slots;
  }
}
