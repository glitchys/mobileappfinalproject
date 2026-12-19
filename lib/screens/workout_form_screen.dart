import 'package:flutter/material.dart';

import '../theme.dart';

import '../helpers.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/auth_service.dart';
import '../services/workout_repository.dart';
import 'exercise_browse_screen.dart';

const List<int> durationOptions = [30, 45, 60, 90];

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen(this.workout);

  final Workout? workout;

  @override
  State<WorkoutFormScreen> createState() => WorkoutFormScreenState();
}

class WorkoutFormScreenState extends State<WorkoutFormScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController muscleGroupController = TextEditingController();
  TextEditingController notesController = TextEditingController();

  DateTime? scheduledFor;
  int durationMinutes = 60;
  String intensity = 'Moderate';
  bool isSaving = false;
  String message = '';

  bool isEditing = false;

  @override
  void initState() {
    super.initState();

    Workout? existing = widget.workout;
    if (existing != null) {
      isEditing = true;
      nameController.text = existing.name;
      muscleGroupController.text = existing.muscleGroup;
      notesController.text = existing.notes;
      scheduledFor = existing.scheduledFor;
      durationMinutes = existing.durationMinutes;
      intensity = existing.intensity;
    }
  }

  Future<void> pickExercise() async {
    Exercise? picked = await Navigator.push<Exercise>(
      context,
      MaterialPageRoute(builder: (context) => ExerciseBrowseScreen()),
    );

    if (picked == null) return;

    setState(() {
      nameController.text = picked.name;
      muscleGroupController.text = picked.category;
    });
  }

  Future<void> pickDateAndTime() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: scheduledFor ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date == null) return;
    if (!mounted) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 18, minute: 0),
    );

    int hour = 18;
    int minute = 0;
    if (time != null) {
      hour = time.hour;
      minute = time.minute;
    }

    setState(() {
      scheduledFor = DateTime(date.year, date.month, date.day, hour, minute);
    });
  }

  Future<void> save() async {
    if (nameController.text.isEmpty) {
      setState(() => message = 'Please give the workout a name.');
      return;
    }

    setState(() {
      isSaving = true;
      message = '';
    });

    WorkoutRepository repository = WorkoutRepository(
      userId: AuthService.getUserId(),
    );

    Workout workout = Workout(
      id: isEditing ? widget.workout!.id : '',
      name: nameController.text,
      muscleGroup: muscleGroupController.text,
      notes: notesController.text,
      scheduledFor: scheduledFor,
      durationMinutes: durationMinutes,
      intensity: intensity,
      isCompleted: isEditing ? widget.workout!.isCompleted : false,
    );

    if (repository.userId.isEmpty) {
      setState(() {
        isSaving = false;
        message = 'You are not signed in.';
      });
      return;
    }

    try {
      if (isEditing) {
        await repository.updateWorkout(workout);
      } else {
        await repository.addWorkout(workout);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      setState(() {
        isSaving = false;
        message = describeError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit workout' : 'New workout'),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Workout name',
                hintText: 'Push day',
              ),
            ),
            Container(height: 12),

            TextField(
              controller: muscleGroupController,
              decoration: InputDecoration(
                labelText: 'Focus',
                hintText: 'Chest and triceps',
              ),
            ),
            Container(height: 12),

            TextField(
              controller: notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes',
                hintText: 'Exercises, sets, weights',
              ),
            ),
            Container(height: 12),

            Card(
              child: ListTile(
                leading: Icon(Icons.fitness_center, color: brandGreen),
                title: Text('Exercise library'),
                subtitle: Text('Pick a real exercise from wger'),
                trailing: Icon(Icons.search),
                onTap: pickExercise,
              ),
            ),
            Container(height: 12),

            Card(
              child: ListTile(
                leading: Icon(Icons.event, color: brandGreen),
                title: Text('Scheduled for'),
                subtitle: Text(
                  scheduledFor == null
                      ? 'Not set'
                      : formatDateTime(scheduledFor!),
                ),
                trailing: Icon(Icons.edit_calendar),
                onTap: pickDateAndTime,
              ),
            ),
            
            buildLabel('Duration'),
            buildDurationRow(),
            
            buildLabel('Intensity'),
            buildIntensityRow(),

            if (message.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: missedRed),
                ),
              ),

            Container(height: 28),
            Container(
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : save,
                child: Text(
                  isSaving
                      ? 'Saving...'
                      : (isEditing ? 'Save changes' : 'Add workout'),
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(2, 18, 2, 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: softGrey,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget buildDurationRow() {
    List<Widget> buttons = [];

    for (int i = 0; i < durationOptions.length; i++) {
      int option = durationOptions[i];
      bool selected = option == durationMinutes;

      buttons.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: ElevatedButton(
              onPressed: () => setState(() => durationMinutes = option),
              style: chipStyle(selected),
              child: Text('$option min', style: TextStyle(fontSize: 12)),
            ),
          ),
        ),
      );
    }

    return Row(children: buttons);
  }

  Widget buildIntensityRow() {
    List<Widget> buttons = [];

    for (int i = 0; i < intensityOptions.length; i++) {
      String option = intensityOptions[i];
      bool selected = option == intensity;

      buttons.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: ElevatedButton(
              onPressed: () => setState(() => intensity = option),
              style: chipStyle(selected),
              child: Text(option, style: TextStyle(fontSize: 12)),
            ),
          ),
        ),
      );
    }

    return Row(children: buttons);
  }
}
