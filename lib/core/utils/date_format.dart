/// Small date helpers so the app does not need an extra formatting package.
class DateFormatter {
  DateFormatter._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// 14:05
  static String time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// 30 Nov 2026
  static String date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// "Today, 14:05", "Yesterday, 09:30" or "28 Nov 2026, 10:00"
  static String friendly(DateTime d, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final dayStart = DateTime(today.year, today.month, today.day);
    final valueDay = DateTime(d.year, d.month, d.day);
    final diff = dayStart.difference(valueDay).inDays;
    if (diff == 0) return 'Today, ${time(d)}';
    if (diff == 1) return 'Yesterday, ${time(d)}';
    return '${date(d)}, ${time(d)}';
  }

  /// Reads a date from Firestore Timestamp, DateTime, milliseconds or ISO text.
  static DateTime? read(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    try {
      // Firestore Timestamp exposes toDate(); this keeps models free of
      // Firebase imports so they can be unit-tested in plain Dart.
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
