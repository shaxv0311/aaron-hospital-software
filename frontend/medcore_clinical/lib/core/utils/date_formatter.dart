const List<String> _englishMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats and parses dates consistently across the application using `dd MMM yyyy`
/// with English month abbreviations (for example `21 Dec 2026`).
class AppDateFormatter {
  const AppDateFormatter._();

  static String format(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _englishMonths[date.month - 1];
    return '$day $month ${date.year}';
  }

  static String formatOrPlaceholder(
    DateTime? date, {
    String placeholder = 'Select Date',
  }) => date == null ? placeholder : format(date);

  static DateTime? parse(String input) {
    final parts = input.trim().toLowerCase().split(RegExp(r'\s+'));
    if (parts.length != 3) return null;
    final day = int.tryParse(parts.first);
    final month =
        _englishMonths.indexWhere((m) => m.toLowerCase() == parts[1]) + 1;
    final year = int.tryParse(parts.last);
    if (day == null || year == null || year < 1000 || month == 0) {
      return null;
    }
    final parsed = DateTime.utc(year, month, day);
    return parsed.month == month && parsed.day == day ? parsed : null;
  }
}

String displayDate(DateTime date) => AppDateFormatter.format(date);

DateTime? parseDate(String value) => AppDateFormatter.parse(value);
