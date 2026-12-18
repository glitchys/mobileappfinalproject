import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models/calendar_event.dart';
import '../services/google_calendar_service.dart';

class CalendarScreen extends StatefulWidget {
  @override
  State<CalendarScreen> createState() => CalendarScreenState();
}

class CalendarScreenState extends State<CalendarScreen> {
  List<CalendarEvent> events = [];
  bool isLoading = false;
  String message = '';

  @override
  void initState() {
    super.initState();
    if (GoogleCalendarService.isConnected()) {
      loadEvents();
    }
  }

  Future<void> connect() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      await GoogleCalendarService.connect();
      List<CalendarEvent> loaded = await GoogleCalendarService.getEvents();
      setState(() {
        events = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
        message = 'Could not connect.\n$error';
      });
    }
  }

  Future<void> loadEvents() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      List<CalendarEvent> loaded = await GoogleCalendarService.getEvents();
      setState(() {
        events = loaded;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
        message = 'Could not load your events.\n$error';
      });
    }
  }

  Future<void> disconnect() async {
    await GoogleCalendarService.disconnect();
    setState(() {
      events = [];
      message = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Google Calendar'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (GoogleCalendarService.isConnected())
            IconButton(icon: Icon(Icons.refresh), onPressed: loadEvents),
        ],
      ),
      body: SafeArea(child: buildBody()),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return Center(child: Text('Loading...'));
    }

    if (!GoogleCalendarService.isConnected()) {
      return buildConnectView();
    }

    return Column(
      children: [
        buildConnectedBar(),
        if (message.isNotEmpty)
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 12),
            padding: EdgeInsets.all(10),
            color: Colors.red.shade50,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red),
            ),
          ),
        Expanded(child: buildEventList()),
      ],
    );
  }

  Widget buildConnectView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month, size: 70, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Connect Google Calendar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'See your real events here and send planned workouts '
              'to your calendar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: connect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text('Connect', style: TextStyle(fontSize: 16)),
              ),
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

  Widget buildConnectedBar() {
    return Container(
      margin: EdgeInsets.all(12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_done, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              GoogleCalendarService.getEmail(),
              style: TextStyle(fontSize: 13),
            ),
          ),
          TextButton(onPressed: disconnect, child: Text('Disconnect')),
        ],
      ),
    );
  }

  Widget buildEventList() {
    if (events.isEmpty) {
      return Center(
        child: Text(
          'No upcoming events.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    List<Widget> cards = [];
    for (int i = 0; i < events.length; i++) {
      cards.add(buildEventCard(events[i]));
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: cards,
    );
  }

  Widget buildEventCard(CalendarEvent event) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 56,
              padding: EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    monthNames[event.start.month - 1].toUpperCase(),
                    style: TextStyle(fontSize: 11, color: Colors.green),
                  ),
                  Text(
                    '${event.start.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    event.isAllDay
                        ? '${formatDate(event.start)}  •  All day'
                        : '${formatDate(event.start)}  •  '
                            '${formatTime(event.start)}',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
