import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../services/auth_service.dart';
import '../services/google_calendar_service.dart';
import '../services/workout_repository.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  List<Workout> workouts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWorkouts();
  }

  Future<void> loadWorkouts() async {
    WorkoutRepository repository = WorkoutRepository(
      userId: AuthService.getUserId(),
    );

    try {
      List<Workout> loaded = await repository.getWorkouts();
      setState(() {
        workouts = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() => isLoading = false);
    }
  }

  int countDone() {
    int total = 0;
    for (int i = 0; i < workouts.length; i++) {
      if (workouts[i].isCompleted) total = total + 1;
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

  Future<void> signOut() async {
    await AuthService.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Icon(Icons.person, color: Colors.green, size: 28),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AuthService.getUserName(),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AuthService.getUserEmail(),
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18),

            Text('Totals', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.list_alt),
                    title: Text('Workouts saved'),
                    trailing: Text(
                      isLoading ? '...' : '${workouts.length}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.check_circle),
                    title: Text('Completed'),
                    trailing: Text(
                      isLoading ? '...' : '${countDone()}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.timer),
                    title: Text('Hours trained'),
                    trailing: Text(
                      isLoading
                          ? '...'
                          : (totalMinutes() / 60).toStringAsFixed(1),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18),

            Text(
              'Google Calendar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  GoogleCalendarService.isConnected()
                      ? Icons.cloud_done
                      : Icons.cloud_off,
                  color: GoogleCalendarService.isConnected()
                      ? Colors.green
                      : Colors.grey,
                ),
                title: Text(
                  GoogleCalendarService.isConnected()
                      ? 'Connected'
                      : 'Not connected',
                ),
                subtitle: Text(
                  GoogleCalendarService.isConnected()
                      ? GoogleCalendarService.getEmail()
                      : 'Connect from the Calendar screen',
                ),
              ),
            ),
            SizedBox(height: 24),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: signOut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                ),
                child: Text('Sign out', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
