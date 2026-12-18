import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/calendar_event.dart';
import '../models/workout.dart';

class GoogleCalendarService {
  static const String url =
      'https://www.googleapis.com/calendar/v3/calendars/primary/events';

  static const List<String> scopes = [
    'https://www.googleapis.com/auth/calendar.events',
  ];

  static GoogleSignInAccount? account;

  static bool isConnected() {
    return account != null;
  }

  static String getEmail() {
    if (account == null) return '';
    return account!.email;
  }

  static Future<void> connect() async {
    GoogleSignInAccount signedIn = await GoogleSignIn.instance.authenticate();
    await signedIn.authorizationClient.authorizeScopes(scopes);
    account = signedIn;
  }

  static Future<void> disconnect() async {
    await GoogleSignIn.instance.disconnect();
    account = null;
  }

  static Future<Map<String, String>> getHeaders() async {
    Map<String, String>? headers =
        await account!.authorizationClient.authorizationHeaders(
      scopes,
      promptIfNecessary: true,
    );

    if (headers == null) {
      throw Exception('Calendar permission was not granted.');
    }

    Map<String, String> result = {};
    result.addAll(headers);
    result['Content-Type'] = 'application/json';
    return result;
  }

  static Future<List<CalendarEvent>> getEvents() async {
    Uri address = Uri.parse(
      '$url?timeMin=${toGoogleTime(DateTime.now())}'
      '&maxResults=20&singleEvents=true&orderBy=startTime',
    );

    Map<String, String> headers = await getHeaders();
    http.Response response = await http.get(address, headers: headers);

    if (response.statusCode != 200) {
      throw Exception('Google Calendar error ${response.statusCode}');
    }

    Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
    List<dynamic> items = body['items'] ?? [];

    List<CalendarEvent> events = [];
    for (int i = 0; i < items.length; i++) {
      events.add(CalendarEvent.fromMap(items[i]));
    }
    return events;
  }

  static Future<void> addWorkout(Workout workout) async {
    DateTime start = workout.scheduledFor!;
    DateTime end = start.add(Duration(minutes: workout.durationMinutes));

    Map<String, dynamic> body = {
      'summary': workout.name,
      'description': 'Focus: ${workout.muscleGroup}\n'
          'Intensity: ${workout.intensity}\n'
          '${workout.notes}',
      'start': {'dateTime': toGoogleTime(start)},
      'end': {'dateTime': toGoogleTime(end)},
      'reminders': {
        'useDefault': false,
        'overrides': [
          {'method': 'popup', 'minutes': 60},
        ],
      },
    };

    Map<String, String> headers = await getHeaders();
    http.Response response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Google Calendar error ${response.statusCode}');
    }
  }

  static String toGoogleTime(DateTime time) {
    Duration offset = time.timeZoneOffset;
    String sign = offset.isNegative ? '-' : '+';
    String hours = pad(offset.inHours.abs());
    String minutes = pad(offset.inMinutes.abs() % 60);

    return '${time.year}-${pad(time.month)}-${pad(time.day)}'
        'T${pad(time.hour)}:${pad(time.minute)}:00$sign$hours:$minutes';
  }

  static String pad(int number) => number < 10 ? '0$number' : '$number';
}
