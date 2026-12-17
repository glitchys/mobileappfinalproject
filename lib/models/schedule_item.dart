abstract class ScheduleItem {
  const ScheduleItem({required this.id});

  final String id;

  String get title;

  DateTime? get startsAt;

  Map<String, dynamic> toMap();
}
