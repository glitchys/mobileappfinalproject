import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/workout.dart';

class WorkoutTile extends StatelessWidget {
  const WorkoutTile({
    super.key,
    required this.workout,
    required this.onToggle,
    required this.onTap,
    required this.onAddToCalendar,
  });

  final Workout workout;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onAddToCalendar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: workout.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          workout.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration:
                workout.isCompleted ? TextDecoration.lineThrough : null,
            color: workout.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Text(_subtitle()),
        trailing: _trailing(),
      ),
    );
  }

  String _subtitle() {
    final parts = <String>[];

    if (workout.muscleGroup.isNotEmpty) parts.add(workout.muscleGroup);

    if (workout.scheduledFor != null) {
      final when = DateFormat('d MMM, HH:mm').format(workout.scheduledFor!);
      parts.add(workout.isMissed ? 'Missed: $when' : when);
    }

    parts.add('${workout.durationMinutes} min');
    parts.add(workout.intensity.name);

    return parts.join('  •  ');
  }

  Widget? _trailing() {
    if (workout.onCalendar) {
      return const Icon(Icons.event_available, color: Colors.green);
    }
    if (workout.scheduledFor == null || workout.isCompleted) return null;

    return IconButton(
      tooltip: 'Add to Google Calendar',
      icon: const Icon(Icons.calendar_month),
      onPressed: onAddToCalendar,
    );
  }
}
