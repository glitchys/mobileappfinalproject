import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models/workout.dart';
import '../services/auth_service.dart';
import '../services/google_calendar_service.dart';
import '../services/workout_repository.dart';
import 'workout_form_screen.dart';

const List<String> filterOptions = ['Planned', 'Today', 'Missed', 'Done'];

class WorkoutsScreen extends StatefulWidget {
  @override
  State<WorkoutsScreen> createState() => WorkoutsScreenState();
}

class WorkoutsScreenState extends State<WorkoutsScreen> {
  WorkoutRepository repository = WorkoutRepository(
    userId: AuthService.getUserId(),
  );

  List<Workout> workouts = [];
  String selectedFilter = 'Planned';
  bool isLoading = true;
  String message = '';

  @override
  void initState() {
    super.initState();
    loadWorkouts();
  }

  Future<void> loadWorkouts() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      List<Workout> loaded = await repository.getWorkouts();
      setState(() {
        workouts = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
        message = 'Could not load your workouts.\n${describeError(error)}';
      });
    }
  }

  List<Workout> visibleWorkouts() {
    List<Workout> result = [];

    for (int i = 0; i < workouts.length; i++) {
      Workout workout = workouts[i];

      if (selectedFilter == 'Planned' && !workout.isCompleted) {
        result.add(workout);
      } else if (selectedFilter == 'Today' &&
          workout.isToday &&
          !workout.isCompleted) {
        result.add(workout);
      } else if (selectedFilter == 'Missed' && workout.isMissed) {
        result.add(workout);
      } else if (selectedFilter == 'Done' && workout.isCompleted) {
        result.add(workout);
      }
    }

    return result;
  }

  Future<void> toggleDone(Workout workout) async {
    bool wasCompleted = workout.isCompleted;

    if (wasCompleted) {
      workout.markNotCompleted();
    } else {
      workout.markCompleted();
    }

    setState(() => message = '');

    try {
      await repository.updateWorkout(workout);
    } catch (error) {
      if (wasCompleted) {
        workout.markCompleted();
      } else {
        workout.markNotCompleted();
      }
      setState(() => message = describeError(error));
      return;
    }

    loadWorkouts();
  }

  Future<void> openForm(Workout? workout) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => WorkoutFormScreen(workout)),
    );
    loadWorkouts();
  }

  Future<void> confirmDelete(Workout workout) async {
    bool? agreed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete workout?'),
          content: Text('"${workout.name}" will be removed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );

    if (agreed == true) {
      try {
        await repository.deleteWorkout(workout.id);
      } catch (error) {
        setState(() => message = describeError(error));
        return;
      }
      loadWorkouts();
    }
  }

  Future<void> sendToCalendar(Workout workout) async {
    if (!GoogleCalendarService.isConnected()) {
      setState(() => message = 'Connect Google Calendar first.');
      return;
    }

    setState(() => message = 'Sending to Google Calendar...');

    try {
      await GoogleCalendarService.addWorkout(workout);

      Workout updated = Workout(
        id: workout.id,
        name: workout.name,
        muscleGroup: workout.muscleGroup,
        notes: workout.notes,
        scheduledFor: workout.scheduledFor,
        durationMinutes: workout.durationMinutes,
        intensity: workout.intensity,
        isCompleted: workout.isCompleted,
        onCalendar: true,
      );
      await repository.updateWorkout(updated);

      setState(() => message = 'Added to your Google Calendar.');
      loadWorkouts();
    } catch (error) {
      setState(() => message = 'Could not add the event.\n$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Workouts'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            buildFilterRow(),
            if (message.isNotEmpty)
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 12),
                padding: EdgeInsets.all(10),
                color: Colors.yellow.shade100,
                child: Text(message, textAlign: TextAlign.center),
              ),
            Expanded(child: buildList()),
            buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget buildFilterRow() {
    List<Widget> buttons = [];

    for (int i = 0; i < filterOptions.length; i++) {
      String option = filterOptions[i];
      bool selected = option == selectedFilter;

      buttons.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: ElevatedButton(
              onPressed: () => setState(() => selectedFilter = option),
              style: ElevatedButton.styleFrom(
                backgroundColor: selected ? Colors.green : Colors.white,
                foregroundColor: selected ? Colors.white : Colors.black54,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(option, style: TextStyle(fontSize: 12)),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(10),
      child: Row(children: buttons),
    );
  }

  Widget buildList() {
    if (isLoading) {
      return Center(child: Text('Loading...'));
    }

    List<Workout> list = visibleWorkouts();

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No workouts in "$selectedFilter".',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    List<Widget> cards = [];
    for (int i = 0; i < list.length; i++) {
      cards.add(buildWorkoutCard(list[i]));
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: cards,
    );
  }

  Widget buildWorkoutCard(Workout workout) {
    Color sideColor = Colors.blue;
    if (workout.isCompleted) sideColor = Colors.green;
    if (workout.isMissed) sideColor = Colors.red;

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 6, color: sideColor),
          Expanded(
            child: ListTile(
              leading: Icon(
                workout.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: workout.isCompleted ? Colors.green : Colors.grey,
                size: 30,
              ),
              title: Text(
                workout.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: workout.isCompleted ? Colors.grey : Colors.black,
                ),
              ),
              subtitle: Text(buildSubtitle(workout)),
              trailing: buildTrailing(workout),
              onTap: () => toggleDone(workout),
              onLongPress: () => confirmDelete(workout),
            ),
          ),
        ],
      ),
    );
  }

  String buildSubtitle(Workout workout) {
    String line = '';

    if (workout.muscleGroup.isNotEmpty) {
      line = '${workout.muscleGroup}  •  ';
    }

    if (workout.scheduledFor != null) {
      line = '$line${formatDateTime(workout.scheduledFor!)}  •  ';
    }

    line = '$line${workout.durationMinutes} min  •  ${workout.intensity}';

    if (workout.isMissed) line = 'MISSED  •  $line';

    return line;
  }

  Widget buildTrailing(Workout workout) {
    if (workout.onCalendar) {
      return Icon(Icons.event_available, color: Colors.green);
    }
    if (workout.scheduledFor == null || workout.isCompleted) {
      return IconButton(
        icon: Icon(Icons.edit, color: Colors.grey),
        onPressed: () => openForm(workout),
      );
    }
    return IconButton(
      icon: Icon(Icons.calendar_month, color: Colors.green),
      onPressed: () => sendToCalendar(workout),
    );
  }

  Widget buildAddButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      child: SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: () => openForm(null),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: Text('Add a workout', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
