import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../models/workout.dart';

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key, this.workout});

  final Workout? workout;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _muscleGroupController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _scheduledFor;
  int _durationMinutes = 60;
  Intensity _intensity = Intensity.moderate;

  bool get _isEditing => widget.workout != null;

  @override
  void initState() {
    super.initState();
    final workout = widget.workout;
    if (workout != null) {
      _nameController.text = workout.name;
      _muscleGroupController.text = workout.muscleGroup;
      _notesController.text = workout.notes;
      _scheduledFor = workout.scheduledFor;
      _durationMinutes = workout.durationMinutes;
      _intensity = workout.intensity;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _muscleGroupController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledFor ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
    );

    setState(() {
      _scheduledFor = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 18,
        time?.minute ?? 0,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<WorkoutController>();

    final workout = Workout(
      id: widget.workout?.id ?? '',
      name: _nameController.text.trim(),
      muscleGroup: _muscleGroupController.text.trim(),
      notes: _notesController.text.trim(),
      scheduledFor: _scheduledFor,
      durationMinutes: _durationMinutes,
      intensity: _intensity,
      isCompleted: widget.workout?.isCompleted ?? false,
      onCalendar: widget.workout?.onCalendar ?? false,
    );

    if (_isEditing) {
      await controller.updateWorkout(workout);
    } else {
      await controller.addWorkout(workout);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit workout' : 'New workout'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout name',
                hintText: 'e.g. Push day',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Give the workout a name'
                  : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _muscleGroupController,
              decoration: const InputDecoration(
                labelText: 'Focus',
                hintText: 'e.g. Chest and triceps',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Exercises, sets, weights',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),

            Card(
              child: ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Scheduled for'),
                subtitle: Text(
                  _scheduledFor == null
                      ? 'Not set'
                      : DateFormat(
                          'EEEE, d MMMM yyyy - HH:mm',
                        ).format(_scheduledFor!),
                ),
                trailing: _scheduledFor == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _scheduledFor = null),
                      ),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 18),

            Text('Duration: $_durationMinutes minutes'),
            Slider(
              value: _durationMinutes.toDouble(),
              min: 15,
              max: 150,
              divisions: 9,
              label: '$_durationMinutes min',
              onChanged: (value) =>
                  setState(() => _durationMinutes = value.round()),
            ),
            const SizedBox(height: 10),

            const Text('Intensity'),
            const SizedBox(height: 8),
            SegmentedButton<Intensity>(
              segments: const [
                ButtonSegment(value: Intensity.light, label: Text('Light')),
                ButtonSegment(
                  value: Intensity.moderate,
                  label: Text('Moderate'),
                ),
                ButtonSegment(value: Intensity.hard, label: Text('Hard')),
              ],
              selected: {_intensity},
              onSelectionChanged: (selection) =>
                  setState(() => _intensity = selection.first),
            ),
            const SizedBox(height: 26),

            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(_isEditing ? 'Save changes' : 'Add workout'),
            ),
          ],
        ),
      ),
    );
  }
}
