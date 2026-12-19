import 'package:flutter/material.dart';

import '../theme.dart';

import '../models/exercise.dart';
import '../services/exercise_service.dart';

class ExerciseBrowseScreen extends StatefulWidget {
  @override
  State<ExerciseBrowseScreen> createState() => ExerciseBrowseScreenState();
}

class ExerciseBrowseScreenState extends State<ExerciseBrowseScreen> {
  List<Exercise> exercises = [];
  String selectedCategory = 'Chest';
  bool isLoading = true;
  String message = '';

  @override
  void initState() {
    super.initState();
    loadExercises();
  }

  Future<void> loadExercises() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      List<Exercise> loaded = await ExerciseService.getExercises(
        selectedCategory,
      );
      setState(() {
        exercises = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        exercises = [];
        isLoading = false;
        message = 'Could not load exercises.\n$error';
      });
    }
  }

  void chooseCategory(String category) {
    setState(() => selectedCategory = category);
    loadExercises();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Exercise library'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            buildCategoryRow(),
            if (message.isNotEmpty)
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 12),
                padding: EdgeInsets.all(10),
                color: noticeTint,
                child: Text(message, textAlign: TextAlign.center),
              ),
            Expanded(child: buildList()),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryRow() {
    List<Widget> buttons = [];

    for (int i = 0; i < categoryNames.length; i++) {
      String option = categoryNames[i];
      bool selected = option == selectedCategory;

      buttons.add(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 3),
          child: ElevatedButton(
            onPressed: () => chooseCategory(option),
            style: chipStyle(selected),
            child: Text(option),
          ),
        ),
      );
    }

    return Container(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 9),
        children: buttons,
      ),
    );
  }

  Widget buildList() {
    if (isLoading) {
      return Center(child: Text('Loading exercises...'));
    }

    if (exercises.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No exercises found.',
            style: TextStyle(color: softGrey),
          ),
        ),
      );
    }

    List<Widget> cards = [];
    for (int i = 0; i < exercises.length; i++) {
      cards.add(buildExerciseCard(exercises[i]));
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: cards,
    );
  }

  Widget buildExerciseCard(Exercise exercise) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: buildPicture(exercise),
        title: Text(
          exercise.name,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          exercise.equipment.isEmpty
              ? exercise.category
              : '${exercise.category}  •  ${exercise.equipment}',
        ),
        trailing: Icon(Icons.add_circle, color: brandGreen),
        onTap: () => Navigator.pop(context, exercise),
      ),
    );
  }

  Widget buildPicture(Exercise exercise) {
    if (exercise.imageUrl.isEmpty) {
      return Container(
        width: 54,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            color: greenTint,
            child: Icon(Icons.fitness_center, color: brandGreen),
          ),
        ),
      );
    }

    return Container(
      width: 54,
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(exercise.imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
