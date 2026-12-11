import '../constants/app_constants.dart';

/// Small helper functions that turn data into nice text.
class Formatters {
  Formatters._();

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// 1850 becomes "৳ 1,850".
  static String currency(num value) {
    final String digits = value.round().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return '${AppConstants.currencySymbol} $buffer';
  }

  /// Returns "Good morning", "Good afternoon" or "Good evening".
  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Returns text like "Friday, 4 December".
  static String dateLabel(DateTime date) {
    return '${_weekdays[date.weekday - 1]}, ${date.day} '
        '${_months[date.month - 1]}';
  }

  /// Returns "Mon", "Tue" ...
  static String weekdayShort(DateTime date) {
    return _weekdays[date.weekday - 1].substring(0, 3);
  }

  /// Returns "4 Dec 2026".
  static String shortDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1].substring(0, 3)} ${date.year}';
  }

  /// Returns "4 Dec 2026, 10:42 AM".
  static String dateTime(DateTime date) {
    final int hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour < 12 ? 'AM' : 'PM';
    return '${shortDate(date)}, $hour12:$minute $period';
  }

  /// Returns "10 min ago", "2 hr ago", "Yesterday" ...
  static String timeAgo(DateTime time) {
    final Duration diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return shortDate(time);
  }
}
