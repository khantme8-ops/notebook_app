import 'package:intl/intl.dart';

/// Human friendly date helpers used across the UI.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dayMonth = DateFormat('d MMM');
  static final DateFormat _full = DateFormat('d MMM yyyy, HH:mm');

  /// "Just now", "12 min ago", "Today 14:05", "Yesterday 09:12", "3 Nov", "3 Nov 2024".
  static String relative(DateTime date, {DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final Duration diff = current.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';

    final DateTime today = DateTime(current.year, current.month, current.day);
    final DateTime target = DateTime(date.year, date.month, date.day);
    final int dayDiff = today.difference(target).inDays;

    if (dayDiff == 0) return 'Today ${_time.format(date)}';
    if (dayDiff == 1) return 'Yesterday ${_time.format(date)}';
    if (date.year == current.year) return _dayMonth.format(date);
    return _full.format(date);
  }

  static String full(DateTime date) => _full.format(date);

  static String dayLabel(DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(date.year, date.month, date.day);
    final int diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEEE').format(date);
    return DateFormat('d MMMM yyyy').format(date);
  }
}
