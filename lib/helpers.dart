import 'dart:async';

const List<String> monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> dayNames = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

String twoDigits(int number) => number < 10 ? '0$number' : '$number';

String formatDate(DateTime date) {
  return '${dayNames[date.weekday - 1]} ${date.day} '
      '${monthNames[date.month - 1]}';
}

String formatTime(DateTime date) {
  return '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

String formatDateTime(DateTime date) {
  return '${formatDate(date)}  ${formatTime(date)}';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String describeError(Object error) {
  if (error is TimeoutException) {
    return 'Could not reach the database. Check your internet and the Firestore rules.';
  }
  return '$error';
}
