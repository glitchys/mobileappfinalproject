import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workout.dart';

class WorkoutRepository {
  WorkoutRepository({required this.userId});

  final String userId;

  static const Duration waitLimit = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> getCollection() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('workouts');
  }

  Future<List<Workout>> getWorkouts() async {
    QuerySnapshot<Map<String, dynamic>> snapshot = await getCollection().get().timeout(waitLimit);

    List<Workout> workouts = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      QueryDocumentSnapshot<Map<String, dynamic>> doc = snapshot.docs[i];
      workouts.add(Workout.fromMap(doc.id, doc.data()));
    }

    workouts.sort(compareByDate);
    return workouts;
  }

  int compareByDate(Workout a, Workout b) {
    if (a.scheduledFor == null) return 1;
    if (b.scheduledFor == null) return -1;
    return a.scheduledFor!.compareTo(b.scheduledFor!);
  }

  Future<void> addWorkout(Workout workout) async {
    await getCollection().add(workout.toMap()).timeout(waitLimit);
  }

  Future<void> updateWorkout(Workout workout) async {
    await getCollection()
        .doc(workout.id)
        .update(workout.toMap())
        .timeout(waitLimit);
  }

  Future<void> deleteWorkout(String workoutId) async {
    await getCollection().doc(workoutId).delete().timeout(waitLimit);
  }
}
