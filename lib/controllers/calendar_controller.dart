import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/calendar_event.dart';
import '../models/workout.dart';
import '../services/google_calendar_service.dart';

class CalendarController extends ChangeNotifier {
  final GoogleCalendarService service = GoogleCalendarService();

  List<CalendarEvent> events = [];
  bool isLoading = false;
  String? error;

  bool get isConnected => service.isConnected;
  String? get email => service.email;

  Future<void> connect() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await service.connect();
      events = await service.fetchEvents();
    } on GoogleSignInException catch (e) {

      error = e.code == GoogleSignInExceptionCode.canceled
          ? null
          : 'Google sign-in failed: ${e.code.name}';
    } catch (e) {
      error = 'Could not reach Google Calendar.\n$e';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadEvents() async {
    if (!isConnected) return;

    isLoading = true;
    notifyListeners();

    try {
      events = await service.fetchEvents();
      error = null;
    } catch (e) {
      error = 'Could not load your events.\n$e';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addWorkoutToCalendar(Workout workout) async {
    await service.addWorkout(workout);
    await loadEvents();
  }

  Future<void> disconnect() async {
    await service.disconnect();
    events = [];
    error = null;
    notifyListeners();
  }
}
