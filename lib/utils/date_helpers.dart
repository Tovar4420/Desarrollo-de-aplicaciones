import 'package:intl/intl.dart';

class DateHelpers {
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String formatDateLong(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'es').format(date);
  }

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return 'hace ${(difference.inDays / 365).floor()} año(s)';
    } else if (difference.inDays > 30) {
      return 'hace ${(difference.inDays / 30).floor()} mes(es)';
    } else if (difference.inDays > 0) {
      return 'hace ${difference.inDays} día(s)';
    } else if (difference.inHours > 0) {
      return 'hace ${difference.inHours} hora(s)';
    } else if (difference.inMinutes > 0) {
      return 'hace ${difference.inMinutes} minuto(s)';
    } else {
      return 'ahora';
    }
  }

  static double calculateHoursDifference(DateTime start, DateTime end) {
    return end.difference(start).inMinutes / 60.0;
  }
}
