import 'schedule_item.dart';

const List<String> intensityOptions = ['Light', 'Moderate', 'Hard'];

class Workout extends ScheduleItem {
  Workout({
    required String id,
    required this.name,
    required this.muscleGroup,
    required this.notes,
    required this.scheduledFor,
    required this.durationMinutes,
    required this.intensity,
    required bool isCompleted,
    required this.onCalendar,
  })  : _isCompleted = isCompleted,
        super(id: id);

  final String name;
  final String muscleGroup;
  final String notes;
  final DateTime? scheduledFor;
  final int durationMinutes;
  final String intensity;
  final bool onCalendar;

  bool _isCompleted;

  bool get isCompleted => _isCompleted;

  void markCompleted() {
    _isCompleted = true;
  }

  void markNotCompleted() {
    _isCompleted = false;
  }

  @override
  String get title => name;

  @override
  DateTime? get startsAt => scheduledFor;

  bool get isMissed {
    if (_isCompleted) return false;
    if (scheduledFor == null) return false;
    return scheduledFor!.isBefore(DateTime.now());
  }

  bool get isToday {
    if (scheduledFor == null) return false;
    DateTime now = DateTime.now();
    return scheduledFor!.year == now.year &&
        scheduledFor!.month == now.month &&
        scheduledFor!.day == now.day;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscleGroup': muscleGroup,
      'notes': notes,
      'scheduledFor':
          scheduledFor == null ? null : scheduledFor!.millisecondsSinceEpoch,
      'durationMinutes': durationMinutes,
      'intensity': intensity,
      'isCompleted': _isCompleted,
      'onCalendar': onCalendar,
    };
  }

  static Workout fromMap(String id, Map<String, dynamic> data) {
    DateTime? scheduled;
    if (data['scheduledFor'] != null) {
      scheduled = DateTime.fromMillisecondsSinceEpoch(data['scheduledFor']);
    }

    return Workout(
      id: id,
      name: data['name'] ?? '',
      muscleGroup: data['muscleGroup'] ?? '',
      notes: data['notes'] ?? '',
      scheduledFor: scheduled,
      durationMinutes: data['durationMinutes'] ?? 60,
      intensity: data['intensity'] ?? 'Moderate',
      isCompleted: data['isCompleted'] ?? false,
      onCalendar: data['onCalendar'] ?? false,
    );
  }
}
