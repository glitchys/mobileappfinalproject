import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../services/auth_service.dart';
import '../services/workout_repository.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'workouts_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<Workout> workouts = [];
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
      WorkoutRepository repository = WorkoutRepository(
        userId: AuthService.getUserId(),
      );
      List<Workout> loaded = await repository.getWorkouts();
      setState(() {
        workouts = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
        message = 'Could not load your workouts.\n$error';
      });
    }
  }

  int countDone() {
    int total = 0;
    for (int i = 0; i < workouts.length; i++) {
      if (workouts[i].isCompleted) total = total + 1;
    }
    return total;
  }

  int countPlanned() {
    int total = 0;
    for (int i = 0; i < workouts.length; i++) {
      if (!workouts[i].isCompleted) total = total + 1;
    }
    return total;
  }

  int countMissed() {
    int total = 0;
    for (int i = 0; i < workouts.length; i++) {
      if (workouts[i].isMissed) total = total + 1;
    }
    return total;
  }

  int totalMinutes() {
    int total = 0;
    for (int i = 0; i < workouts.length; i++) {
      if (workouts[i].isCompleted) {
        total = total + workouts[i].durationMinutes;
      }
    }
    return total;
  }

  int donePercent() {
    if (workouts.isEmpty) return 0;
    return ((countDone() / workouts.length) * 100).round();
  }

  Future<void> openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    loadWorkouts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout Logger'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: loadWorkouts,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            buildGreeting(),
            SizedBox(height: 16),
            buildProgressCard(),
            SizedBox(height: 16),
            Text(
              'Your numbers',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            buildStatsGrid(),
            SizedBox(height: 20),
            buildMenuButton(
              Icons.list_alt,
              'My Workouts',
              'Plan, edit and tick off sessions',
              WorkoutsScreen(),
            ),
            buildMenuButton(
              Icons.calendar_month,
              'Google Calendar',
              'See your events and sync workouts',
              CalendarScreen(),
            ),
            buildMenuButton(
              Icons.person,
              'Profile',
              'Your account and totals',
              ProfileScreen(),
            ),
            if (message.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildGreeting() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.fitness_center, color: Colors.white),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${AuthService.getUserName()}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                isLoading
                    ? 'Loading your workouts...'
                    : '${workouts.length} workouts saved',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildProgressCard() {
    int percent = donePercent();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Completed',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('$percent%'),
              ],
            ),
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Expanded(
                    flex: percent,
                    child: Container(height: 14, color: Colors.green),
                  ),
                  Expanded(
                    flex: 100 - percent,
                    child: Container(height: 14, color: Colors.grey.shade300),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.9,
      children: [
        buildStatCard('Planned', '${countPlanned()}', Colors.blue),
        buildStatCard('Missed', '${countMissed()}', Colors.red),
        buildStatCard('Done', '${countDone()}', Colors.green),
        buildStatCard(
          'Hours',
          (totalMinutes() / 60).toStringAsFixed(1),
          Colors.orange,
        ),
      ],
    );
  }

  Widget buildStatCard(String label, String value, Color color) {
    return Card(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            child: Container(width: 6, color: color),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(label, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuButton(
    IconData icon,
    String title,
    String subtitle,
    Widget screen,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 30),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right),
        onTap: () => openScreen(screen),
      ),
    );
  }
}
