import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/calendar_controller.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CalendarController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Calendar'),
        actions: [
          if (c.isConnected)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: c.loadEvents,
            ),
        ],
      ),
      body: _body(c),
    );
  }

  Widget _body(CalendarController c) {
    if (c.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!c.isConnected) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_month, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Connect Google Calendar to see your events and send planned '
                'workouts to it.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: c.connect,
                child: const Text('Connect Google Calendar'),
              ),
              if (c.error != null) ...[
                const SizedBox(height: 16),
                Text(c.error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      );
    }

    if (c.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: c.loadEvents,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (c.events.isEmpty) {
      return const Center(child: Text('No upcoming events.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: c.events.length,
      itemBuilder: (context, i) {
        final event = c.events[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(event.title),
            subtitle: Text(
              event.isAllDay
                  ? '${DateFormat('EEE, d MMM').format(event.start)} - All day'
                  : DateFormat('EEE, d MMM - HH:mm').format(event.start),
            ),
          ),
        );
      },
    );
  }
}
