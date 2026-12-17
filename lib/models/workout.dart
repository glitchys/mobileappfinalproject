import 'package:cloud_firestore/cloud_firestore.dart';

import 'schedule_item.dart';

enum Intensity { light, moderate, hard }

class Workout extends ScheduleItem {
  const Workout({
    required super.id,
    required this.name,
    this.muscleGroup = '',
    this.notes = '',
    this.scheduledFor,
    this.durationMinutes = 60,
    this.intensity = Intensity.moderate,
    this.isCompleted = false,
    this.onCalendar = false,
  });

  final String name;
  final String muscleGroup;
  final String notes;
  final DateTime? scheduledFor;
  final int durationMinutes;
  final Intensity intensity;
  final bool isCompleted;
  final bool onCalendar;

  @override
  String get title => name;

  @override
  DateTime? get startsAt => scheduledFor;

  bool get isMissed {
    if (isCompleted || scheduledFor == null) return false;
    return scheduledFor!.isBefore(DateTime.now());
  }

  bool get isToday {
    if (scheduledFor == null) return false;
    final now = DateTime.now();
    return scheduledFor!.year == now.year &&
        scheduledFor!.month == now.month &&
        scheduledFor!.day == now.day;
  }

  DateTime? get endsAt =>
      scheduledFor?.add(Duration(minutes: durationMinutes));

  Workout copyWith({
    String? name,
    String? muscleGroup,
    String? notes,
    DateTime? scheduledFor,
    int? durationMinutes,
    Intensity? intensity,
    bool? isCompleted,
    bool? onCalendar,
  }) {
    return Workout(
      id: id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      notes: notes ?? this.notes,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      intensity: intensity ?? this.intensity,
      isCompleted: isCompleted ?? this.isCompleted,
      onCalendar: onCalendar ?? this.onCalendar,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscleGroup': muscleGroup,
      'notes': notes,
      'scheduledFor':
          scheduledFor == null ? null : Timestamp.fromDate(scheduledFor!),
      'durationMinutes': durationMinutes,
      'intensity': intensity.name,
      'isCompleted': isCompleted,
      'onCalendar': onCalendar,
    };
  }

  factory Workout.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Workout(
      id: doc.id,
      name: data['name'] ?? '',
      muscleGroup: data['muscleGroup'] ?? '',
      notes: data['notes'] ?? '',
      scheduledFor: (data['scheduledFor'] as Timestamp?)?.toDate(),
      durationMinutes: data['durationMinutes'] ?? 60,
      intensity: Intensity.values.firstWhere(
        (i) => i.name == data['intensity'],
        orElse: () => Intensity.moderate,
      ),
      isCompleted: data['isCompleted'] ?? false,
      onCalendar: data['onCalendar'] ?? false,
    );
  }
}
