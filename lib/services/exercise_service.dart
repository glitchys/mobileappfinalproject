import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exercise.dart';

const List<String> categoryNames = [
  'Abs',
  'Arms',
  'Back',
  'Chest',
  'Legs',
  'Shoulders',
  'Cardio',
];

class ExerciseService {
  static const String url = 'https://wger.de/api/v2/exerciseinfo/';

  static const Map<String, int> categoryIds = {
    'Abs': 10,
    'Arms': 8,
    'Back': 12,
    'Chest': 11,
    'Legs': 9,
    'Shoulders': 13,
    'Cardio': 15,
  };

  static Future<List<Exercise>> getExercises(String category) async {
    int categoryId = categoryIds[category] ?? 10;

    Uri address = Uri.parse(
      '$url?category=$categoryId&limit=40&format=json',
    );

    http.Response response = await http.get(address);

    if (response.statusCode != 200) {
      throw Exception('Exercise API error ${response.statusCode}');
    }

    Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
    List<dynamic> results = body['results'] ?? [];

    List<Exercise> exercises = [];
    for (int i = 0; i < results.length; i++) {
      Exercise exercise = Exercise.fromMap(results[i]);
      if (exercise.name.isNotEmpty) {
        exercises.add(exercise);
      }
    }

    return exercises;
  }
}
