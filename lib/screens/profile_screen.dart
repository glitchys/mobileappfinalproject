import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/calendar_controller.dart';
import '../controllers/workout_controller.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;
    final workouts = context.watch<WorkoutController>();
    final calendar = context.watch<CalendarController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user?.displayName ?? 'Athlete'),
              subtitle: Text(user?.email ?? ''),
            ),
          ),
          const SizedBox(height: 18),

          const Text('Your training'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Total'),
                  trailing: Text('${workouts.allWorkouts.length}'),
                ),
                ListTile(
                  title: const Text('Completed'),
                  trailing: Text('${workouts.doneCount}'),
                ),
                ListTile(
                  title: const Text('Missed'),
                  trailing: Text('${workouts.missedCount}'),
                ),
                ListTile(
                  title: const Text('Hours trained'),
                  trailing: Text(
                    (workouts.totalMinutes / 60).toStringAsFixed(1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const Text('Google Calendar'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                calendar.isConnected ? Icons.cloud_done : Icons.cloud_off,
              ),
              title: Text(
                calendar.isConnected ? 'Connected' : 'Not connected',
              ),
              subtitle: Text(calendar.email ?? 'Connect from the Calendar tab'),
              trailing: calendar.isConnected
                  ? TextButton(
                      onPressed: calendar.disconnect,
                      child: const Text('Disconnect'),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 18),

          FilledButton.tonal(
            onPressed: auth.signOut,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
