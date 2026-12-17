import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/calendar_controller.dart';
import '../controllers/workout_controller.dart';
import '../models/workout.dart';
import '../widgets/workout_tile.dart';
import 'workout_form_screen.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  void _openForm(BuildContext context, {Workout? workout}) {
    final controller = context.read<WorkoutController>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: WorkoutFormScreen(workout: workout),
        ),
      ),
    );
  }

  Future<void> _addToCalendar(BuildContext context, Workout workout) async {
    final calendar = context.read<CalendarController>();
    final workouts = context.read<WorkoutController>();
    final messenger = ScaffoldMessenger.of(context);

    if (!calendar.isConnected) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Connect Google Calendar first.')),
      );
      return;
    }

    try {
      await calendar.addWorkoutToCalendar(workout);
      await workouts.updateWorkout(workout.copyWith(onCalendar: true));
      messenger.showSnackBar(
        const SnackBar(content: Text('Added to your Google Calendar')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkoutController>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Workouts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('New workout'),
      ),
      body: Column(
        children: [
          _summary(controller),
          _filters(controller),
          Expanded(child: _list(context, controller)),
        ],
      ),
    );
  }

  Widget _summary(WorkoutController c) {
    final total = c.allWorkouts.length;
    final progress = total == 0 ? 0.0 : c.doneCount / total;
    final hours = (c.totalMinutes / 60).toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '${c.plannedCount} planned   •   ${c.missedCount} missed   •   '
              '${c.doneCount} done',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress, minHeight: 8),
            const SizedBox(height: 6),
            Text('$hours hours trained'),
          ],
        ),
      ),
    );
  }

  Widget _filters(WorkoutController c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: WorkoutFilter.values.map((f) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f.name),
              selected: c.filter == f,
              onSelected: (_) => c.setFilter(f),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _list(BuildContext context, WorkoutController c) {
    if (c.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (c.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            c.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final workouts = c.visibleWorkouts;
    if (workouts.isEmpty) {
      return const Center(child: Text('Nothing here yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
      itemCount: workouts.length,
      itemBuilder: (context, i) {
        final workout = workouts[i];
        return Dismissible(
          key: ValueKey(workout.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red.shade100,
            child: const Icon(Icons.delete, color: Colors.red),
          ),
          onDismissed: (_) => c.deleteWorkout(workout),
          child: WorkoutTile(
            workout: workout,
            onToggle: () => c.toggleDone(workout),
            onTap: () => _openForm(context, workout: workout),
            onAddToCalendar: () => _addToCalendar(context, workout),
          ),
        );
      },
    );
  }
}
