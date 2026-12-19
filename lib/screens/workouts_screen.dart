import 'package:flutter/material.dart';

import '../theme.dart';

import '../helpers.dart';
import '../models/workout.dart';
import '../services/auth_service.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Workouts'),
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
                color: noticeTint,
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
              style: chipStyle(selected),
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
            workouts.isEmpty
                ? 'Nothing saved yet. Add a workout below.'
                : 'No workouts in "$selectedFilter".',
            textAlign: TextAlign.center,
            style: TextStyle(color: softGrey),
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
    Color sideColor = plannedBlue;
    if (workout.isCompleted) sideColor = brandGreen;
    if (workout.isMissed) sideColor = missedRed;

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 6),
            child: ListTile(
              leading: Icon(
                workout.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: workout.isCompleted ? brandGreen : softGrey,
                size: 30,
              ),
              title: Text(
                workout.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: workout.isCompleted ? softGrey : brandDark,
                ),
              ),
              subtitle: Text(buildSubtitle(workout)),
              trailing: buildTrailing(workout),
              onTap: () => toggleDone(workout),
              onLongPress: () => confirmDelete(workout),
            ),
          ),
          Positioned(
            left: 0,
            top: 12,
            bottom: 12,
            width: 5,
            child: Container(
              decoration: BoxDecoration(
                color: sideColor,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String buildSubtitle(Workout workout) {
    String top = '';

    if (workout.muscleGroup.isNotEmpty) {
      top = workout.muscleGroup;
    }

    if (workout.scheduledFor != null) {
      String when = formatDateTime(workout.scheduledFor!);
      top = top.isEmpty ? when : '$top  •  $when';
    }

    if (workout.isMissed) {
      top = top.isEmpty ? 'Missed' : 'Missed  •  $top';
    }

    String bottom = '${workout.durationMinutes} min  •  ${workout.intensity}';

    return top.isEmpty ? bottom : '$top\n$bottom';
  }

  Widget buildTrailing(Workout workout) {
    return TextButton(
      onPressed: () => openForm(workout),
      child: Icon(Icons.edit, color: softGrey),
    );
  }

  Widget buildAddButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      child: Container(
        height: 50,
        child: ElevatedButton(
          onPressed: () => openForm(null),
          child: Text('Add a workout', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
