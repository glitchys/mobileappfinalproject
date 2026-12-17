import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/calendar_event.dart';
import '../models/workout.dart';

class GoogleCalendarService {
  static const String _url =
      'https://www.googleapis.com/calendar/v3/calendars/primary/events';

  static const List<String> scopes = [
    'https://www.googleapis.com/auth/calendar.events',
  ];

  GoogleSignInAccount? _account;

  bool get isConnected => _account != null;
  String? get email => _account?.email;

  Future<void> connect() async {
    final account = await GoogleSignIn.instance.authenticate();

    await account.authorizationClient.authorizeScopes(scopes);
    _account = account;
  }

  Future<void> disconnect() async {
    await GoogleSignIn.instance.disconnect();
    _account = null;
  }

  Future<Map<String, String>> _headers() async {
    final headers = await _account!.authorizationClient.authorizationHeaders(
      scopes,
      promptIfNecessary: true,
    );
    if (headers == null) {
      throw Exception('Calendar permission was not granted.');
    }
    return {...headers, 'Content-Type': 'application/json'};
  }

  Future<List<CalendarEvent>> fetchEvents() async {
    final uri = Uri.parse(_url).replace(
      queryParameters: {
        'timeMin': _rfc3339(DateTime.now()),
        'maxResults': '20',
        'singleEvents': 'true',
        'orderBy': 'startTime',
      },
    );

    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw Exception('Google Calendar error ${response.statusCode}');
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes));

    final items = (body['items'] as List?) ?? [];

    return items
        .map((item) => CalendarEvent.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> addWorkout(Workout workout) async {
    final start = workout.scheduledFor!;
    final end = start.add(Duration(minutes: workout.durationMinutes));

    final body = {
      'summary': workout.name,
      'description': [
        if (workout.muscleGroup.isNotEmpty) 'Focus: ${workout.muscleGroup}',
        'Intensity: ${workout.intensity.name}',
        if (workout.notes.isNotEmpty) workout.notes,
      ].join('\n'),
      'start': {'dateTime': _rfc3339(start)},
      'end': {'dateTime': _rfc3339(end)},
      'reminders': {
        'useDefault': false,
        'overrides': [
          {'method': 'popup', 'minutes': 60},
        ],
      },
    };

    final response = await http.post(
      Uri.parse(_url),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Google Calendar error ${response.statusCode}');
    }
  }

  static String _rfc3339(DateTime time) {
    final offset = time.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hh = offset.inHours.abs().toString().padLeft(2, '0');
    final mm = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');

    String two(int n) => n.toString().padLeft(2, '0');

    return '${time.year}-${two(time.month)}-${two(time.day)}'
        'T${two(time.hour)}:${two(time.minute)}:00$sign$hh:$mm';
  }
}
