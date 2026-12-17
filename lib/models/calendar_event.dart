import 'schedule_item.dart';

class CalendarEvent extends ScheduleItem {
  const CalendarEvent({
    required super.id,
    required this.title,
    required this.start,
    this.isAllDay = false,
  });

  @override
  final String title;

  final DateTime start;
  final bool isAllDay;

  @override
  DateTime? get startsAt => start;

  @override
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'start': start.toIso8601String(),
      'isAllDay': isAllDay,
    };
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    final start = json['start'] as Map<String, dynamic>? ?? {};
    final dateTime = start['dateTime'] as String?;
    final date = start['date'] as String?;

    return CalendarEvent(
      id: json['id'] ?? '',
      title: json['summary'] ?? '(no title)',
      start:
          DateTime.tryParse(dateTime ?? date ?? '')?.toLocal() ??
          DateTime.now(),
      isAllDay: dateTime == null,
    );
  }
}
