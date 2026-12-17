import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workout.dart';

class WorkoutRepository {
  WorkoutRepository(this.userId);

  final String userId;

  CollectionReference<Map<String, dynamic>> get _workouts =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('workouts');

  Stream<List<Workout>> watchWorkouts() {
    return _workouts.snapshots().map(
      (snapshot) => snapshot.docs.map(Workout.fromFirestore).toList(),
    );
  }

  Future<void> add(Workout workout) => _workouts.add(workout.toMap());

  Future<void> update(Workout workout) =>
      _workouts.doc(workout.id).update(workout.toMap());

  Future<void> delete(String workoutId) => _workouts.doc(workoutId).delete();
}
