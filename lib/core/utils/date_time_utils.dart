import 'package:intl/intl.dart';

class DateTimeUtils {
  DateTimeUtils._();

  static String greetingForHour(int hour) {
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  static String formatDayDate(DateTime date) {
    final days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dayName = days[date.weekday - 1];
    final monthName = months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatTime(int minutesFromMidnight, {bool use24Hour = true}) {
    final hour = (minutesFromMidnight ~/ 60) % 24;
    final minute = minutesFromMidnight % 60;
    if (use24Hour) {
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12:${minute.toString().padLeft(2, '0')} $period';
  }

  static String formatDeadlineCountdown(DateTime deadline, DateTime now) {
    final diff = deadline.difference(now);
    if (diff.isNegative) {
      final overdue = now.difference(deadline);
      if (overdue.inDays >= 1) return 'Terlewat ${overdue.inDays} hari';
      if (overdue.inHours >= 1) return 'Terlewat ${overdue.inHours} jam';
      return 'Baru saja terlewat';
    }
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lagi';
    if (diff.inHours < 24) return '${diff.inHours} jam lagi';
    if (diff.inDays == 1) return 'Besok • ${DateFormat('HH:mm').format(deadline)}';
    return '${diff.inDays} hari lagi';
  }

  static String dateKey(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  static int weekdayFromDate(DateTime dt) => dt.weekday; // 1 = Mon .. 7 = Sun

  static String weekdayLabel(int weekday) {
    const names = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return names[(weekday - 1).clamp(0, 6)];
  }
}
