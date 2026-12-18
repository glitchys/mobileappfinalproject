import 'schedule_item.dart';

class CalendarEvent extends ScheduleItem {
  CalendarEvent({
    required String id,
    required this.eventTitle,
    required this.start,
    required this.isAllDay,
  }) : super(id: id);

  final String eventTitle;
  final DateTime start;
  final bool isAllDay;

  @override
  String get title => eventTitle;

  @override
  DateTime? get startsAt => start;

  @override
  Map<String, dynamic> toMap() {
    return {
      'title': eventTitle,
      'start': start.toString(),
      'isAllDay': isAllDay,
    };
  }

  static CalendarEvent fromMap(Map<String, dynamic> data) {
    Map<String, dynamic> startField = data['start'] ?? {};
    String? dateTimeText = startField['dateTime'];
    String? dateText = startField['date'];

    DateTime start = DateTime.now();
    if (dateTimeText != null) {
      start = DateTime.parse(dateTimeText).toLocal();
    } else if (dateText != null) {
      start = DateTime.parse(dateText);
    }

    return CalendarEvent(
      id: data['id'] ?? '',
      eventTitle: data['summary'] ?? '(no title)',
      start: start,
      isAllDay: dateTimeText == null,
    );
  }
}
