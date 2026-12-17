import 'dart:async';

import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../services/workout_repository.dart';

enum WorkoutFilter { planned, today, missed, done }

class WorkoutController extends ChangeNotifier {
  WorkoutController(this.repository) {
    _subscription = repository.watchWorkouts().listen(
      (workouts) {
        _workouts = workouts;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (Object e) {
        isLoading = false;
        errorMessage = e.toString().contains('permission-denied')
            ? 'Firestore refused the request.\n'
                  'Check the security rules in the Firebase Console.'
            : 'Could not load your workouts.\n$e';
        notifyListeners();
      },
    );
  }

  final WorkoutRepository repository;
  StreamSubscription<List<Workout>>? _subscription;

  List<Workout> _workouts = [];
  WorkoutFilter filter = WorkoutFilter.planned;
  bool isLoading = true;
  String? errorMessage;

  List<Workout> get allWorkouts => _workouts;

  int get doneCount => _workouts.where((w) => w.isCompleted).length;
  int get plannedCount => _workouts.where((w) => !w.isCompleted).length;
  int get missedCount => _workouts.where((w) => w.isMissed).length;

  int get totalMinutes => _workouts
      .where((w) => w.isCompleted)
      .fold(0, (sum, w) => sum + w.durationMinutes);

  List<Workout> get visibleWorkouts {
    final list = _workouts.where((workout) {
      switch (filter) {
        case WorkoutFilter.planned:
          return !workout.isCompleted;
        case WorkoutFilter.today:
          return workout.isToday && !workout.isCompleted;
        case WorkoutFilter.missed:
          return workout.isMissed;
        case WorkoutFilter.done:
          return workout.isCompleted;
      }
    }).toList();

    list.sort((a, b) {
      if (a.scheduledFor == null) return 1;
      if (b.scheduledFor == null) return -1;
      return a.scheduledFor!.compareTo(b.scheduledFor!);
    });

    return list;
  }

  void setFilter(WorkoutFilter newFilter) {
    filter = newFilter;
    notifyListeners();
  }

  Future<void> addWorkout(Workout workout) => repository.add(workout);

  Future<void> updateWorkout(Workout workout) => repository.update(workout);

  Future<void> deleteWorkout(Workout workout) => repository.delete(workout.id);

  Future<void> toggleDone(Workout workout) => repository.update(
    workout.copyWith(isCompleted: !workout.isCompleted),
  );

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
