# Workout Logger

A Flutter app for planning and tracking gym sessions. You schedule a workout,
mark it done when you finish, and see how many hours you have trained.
Workouts are stored in **Cloud Firestore**, accounts use **Firebase
Authentication**, and the app talks to the **Google Calendar API** so a
planned session can be pushed into your real calendar with a reminder.

Final project for Mobile Application Development.

---

## Main features

- **Sign up / sign in** with email and password (Firebase Authentication)
- **Plan a workout** — name, focus (chest, legs, …), notes, date and time,
  duration, intensity (light / moderate / hard)
- **Tick a session off** when it is done, swipe left to delete
- **Filters**: Planned, Today, Missed, Done
- **Training summary** — planned / missed / done counts, completion bar,
  and total hours trained
- **Google Calendar integration**
  - see your real upcoming events inside the app
  - send any scheduled workout to your calendar as an event lasting exactly
    the duration you picked, with a popup reminder 60 minutes before
- Everything syncs live: the list updates by itself when the data changes

---

## Database — Cloud Firestore

Each user's workouts live under their own user id, so one person can never
read another person's data:

```
users/{uid}/workouts/{workoutId}
```

A workout document:

| Field             | Type      | Meaning                           |
|-------------------|-----------|-----------------------------------|
| `name`            | string    | e.g. "Push day"                   |
| `muscleGroup`     | string    | What the session focuses on       |
| `notes`           | string    | Exercises, sets, weights          |
| `scheduledFor`    | timestamp | When you plan to train (nullable) |
| `durationMinutes` | number    | How long the session lasts        |
| `intensity`       | string    | `light`, `moderate` or `hard`     |
| `isCompleted`     | bool      | Finished or not                   |
| `onCalendar`      | bool      | Already pushed to Google Calendar |

Reads use `snapshots()`, which is a **live stream** — Firestore pushes a new
list whenever anything changes, so there is no manual refresh anywhere.

Security rules are in [`firestore.rules`](firestore.rules).

---

## API — Google Calendar API v3

A real external API over HTTPS, not a mock or a local JSON file.

| What                 | Request                                                        |
|----------------------|----------------------------------------------------------------|
| Read upcoming events | `GET https://www.googleapis.com/calendar/v3/calendars/primary/events` |
| Create an event      | `POST https://www.googleapis.com/calendar/v3/calendars/primary/events` |

- Google Sign-In gives the app an **OAuth access token**.
- The token goes into the `Authorization: Bearer ...` header of every request.
- The JSON that comes back is parsed in `CalendarEvent.fromMap()`.
- Scope requested: `https://www.googleapis.com/auth/calendar.events`

All of it lives in
[`lib/services/google_calendar_service.dart`](lib/services/google_calendar_service.dart).

---

## Object oriented programming

| Principle         | Where                                                                       |
|-------------------|-----------------------------------------------------------------------------|
| **Abstraction**   | `ScheduleItem` is an abstract class. It declares `title`, `startsAt` and `toMap()` without writing them, so it can never be created on its own. |
| **Inheritance**   | `Workout extends ScheduleItem` and `CalendarEvent extends ScheduleItem`. Both get `id` for free. |
| **Polymorphism**  | Both subclasses override the same three members with their own version. `Workout.title` returns its `name`; `CalendarEvent.title` is a stored field. Same name, different behaviour. |
| **Encapsulation** | `WorkoutRepository` hides every Firestore call behind `add` / `update` / `delete`. `GoogleCalendarService` hides the HTTP requests and the access token. The screens never touch Firebase or `http` directly. |

Why `ScheduleItem` is the right abstraction here: a planned workout and a
calendar event are both *something that happens at a time and has a title*.
That is exactly what the base class declares, which is why the Calendar screen
and the Workouts screen can be written the same way.

| Class                   | Purpose                                                        |
|-------------------------|-----------------------------------------------------------------|
| `ScheduleItem`          | Abstract parent of the two data models                          |
| `Workout`               | One session; knows `isMissed`, `isToday` and `endsAt` itself    |
| `CalendarEvent`         | One event from the Google Calendar API                          |
| `AuthService`           | Wraps Firebase Authentication                                   |
| `WorkoutRepository`     | All Cloud Firestore reads and writes                            |
| `GoogleCalendarService` | All Google Calendar HTTP requests                               |

There is no state-management package. Every screen is a `StatefulWidget`
that loads its data in `initState()` with `await`, stores it in a field, and
calls `setState()` to redraw — exactly the pattern from Lecture 4 and the
API lecture.

---

## Where each lecture is used

Everything in `lib/` comes from the course lectures, with the exceptions
listed at the bottom of this table.

| Lecture | Topic | Used in |
|---|---|---|
| 1 | `MaterialApp`, `Scaffold`, `AppBar`, `Center`, `Text`, pubspec | every screen |
| 2 | `Container`, `SafeArea`, padding / margin, `EdgeInsets` | every screen |
| 2 | `Row`, `Column`, `mainAxisAlignment`, `crossAxisAlignment` | every screen |
| 2 | `Expanded` and `flex` | the progress bar on the Home screen, filter buttons |
| 2 | `ListView` | workout list, event list, forms |
| 2 | `ListTile` (leading / title / subtitle / trailing / onTap / onLongPress) | workout cards, menu, profile rows |
| 3 | `Card` | every list item and panel |
| 3 | `ClipRRect` | rounding the progress bar |
| 3 | `GridView.count` | the four stat tiles on the Home screen |
| 3 | `Stack` + `Positioned` | the coloured stripe on each stat tile |
| 4 | ternary operator `? :` | selected buttons, completed styling, every conditional label |
| 4 | `ElevatedButton`, `TextButton` | all buttons |
| 4 | `Navigator.push`, `Navigator.pop`, `MaterialPageRoute` | moving between all screens |
| 4 | Dart functions (all four types) and fat arrow `=>` | `helpers.dart`, every screen method |
| 4 | `setState` | all state changes in the app |
| 4 | `final` vs `const` | model fields, constant lists |
| OOP | `List`, `Map`, `List<Map>` | Firestore documents and the Calendar JSON |
| OOP | abstract class + abstract method | `ScheduleItem` |
| OOP | encapsulation (`_` private field + getter + method) | `Workout._isCompleted`, `markCompleted()` |
| OOP | inheritance (`extends`) | `Workout` and `CalendarEvent` extend `ScheduleItem` |
| OOP | polymorphism (`@override`) | both subclasses override `title`, `startsAt`, `toMap()` |
| OOP | constructors | every model and widget |
| API | what an API is, request / response, JSON | `google_calendar_service.dart` |
| API | `jsonDecode` | parsing the Calendar response |
| API | `async` / `await` / `Future` | every database and network call |
| API | widget lifecycle `initState()` / `build()` | every `StatefulWidget` |

### Outside the lectures, and why

| Thing | Why it is unavoidable |
|---|---|
| `firebase_core`, `firebase_auth`, `cloud_firestore` | The assignment requires a working database and the project needs accounts. No database was covered in the lectures. |
| `google_sign_in` | The Google Calendar API needs an OAuth token. There is no way to call it without one. |
| `http` | The assignment requires a real API call. |
| `showDatePicker` / `showTimePicker` | Picking a date. Both are `async` functions returning a `Future`, so they are used exactly the way the API lecture teaches `await`. |
| `TextField` | Text input. Lecture 1 lists text inputs as part of the framework. |

### Deliberately not used

`provider`, `ChangeNotifier`, `StreamBuilder`, `Stream`, `enum`,
`Dismissible`, `SegmentedButton`, `Slider`, `ChoiceChip`, `NavigationBar`,
`FilledButton`, `Form` / `TextFormField` / `GlobalKey`,
`FloatingActionButton`, `CircularProgressIndicator`,
`LinearProgressIndicator`, `Checkbox`, `SnackBar`, `switch`, `factory`
constructors, and the `intl` package.

State is handled with `setState`, lists are loaded with `await` and a
`Future`, and the progress bar is built from `Row` + `Expanded` + `flex`.


---

## Project structure

```
lib/
  main.dart                       app start, Firebase init, first screen
  firebase_options.dart           Firebase keys
  helpers.dart                    date formatting functions
  models/
    schedule_item.dart            abstract parent class
    workout.dart                  Workout model
    calendar_event.dart           Google Calendar event model
  services/
    auth_service.dart             Firebase Authentication
    workout_repository.dart       Cloud Firestore
    google_calendar_service.dart  Google Calendar REST API
  screens/
    login_screen.dart             sign in / register
    home_screen.dart              dashboard, stats, menu
    workouts_screen.dart          list, filters, add to calendar
    workout_form_screen.dart      add / edit a workout
    calendar_screen.dart          Google Calendar events
    profile_screen.dart           account, totals, sign out
```

### How the data flows

```
initState() -> WorkoutRepository.getWorkouts()  (await)
            -> Workout.fromMap() for each document
            -> setState() -> build() redraws the list
```

```
Connect button -> GoogleCalendarService.connect()    (OAuth token)
               -> GoogleCalendarService.getEvents()  (HTTPS GET + jsonDecode)
               -> CalendarEvent.fromMap() for each item
               -> setState() -> build() redraws the list
```

---

## How to run it

### 1. Requirements

- Flutter SDK 3.9 or newer (`flutter --version`)
- An Android device or emulator, or an iOS simulator
- A Google account

### 2. Get the code

```bash
git clone <this-repository-url>
cd mobileappfinalproject
flutter pub get
```

### 3. Create a Firebase project

1. Go to <https://console.firebase.google.com> and create a project.
2. **Build → Authentication → Get started → Sign-in method →** enable
   **Email/Password**.
3. **Build → Firestore Database → Create database**, then paste
   `firestore.rules` into the **Rules** tab and publish.

### 4. Connect the app to Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Pick your project and select **android** and **ios**. This writes
`lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`.

> `firebase_options.dart` is committed, so the app already points at the
> project it was built against. Run the command above to point it at yours.

### 5. Turn on the Google Calendar API

1. Open <https://console.cloud.google.com> and choose the **same project**.
2. **APIs & Services → Library →** search **Google Calendar API** → **Enable**.
3. **APIs & Services → OAuth consent screen →** fill it in and add your own
   Google account under **Test users**.

**Android** — Google Sign-In needs your signing fingerprint:

```bash
cd android && ./gradlew signingReport
```

Copy the debug **SHA-1** into Firebase Console → Project settings → your
Android app → **Add fingerprint**, then download `google-services.json` again.

**iOS** — `Info.plist` needs the OAuth client. Both keys are already set in
this repo (`GIDClientID` and the `CFBundleURLSchemes` entry). If you switch to
your own Firebase project, copy `CLIENT_ID` and `REVERSED_CLIENT_ID` out of
your new `GoogleService-Info.plist` and replace them.

### 6. Run

```bash
flutter run
```

Register an account, add a workout with a date, then open the **Calendar**
tab and tap **Connect Google Calendar**.

---

## Notes

- `google-services.json` and `GoogleService-Info.plist` are **not** committed.
  Each developer generates their own with `flutterfire configure`.
- The bundle identifier is still `com.studenttasks.studentTaskManager`,
  because the Firebase apps were registered against it. Changing it means
  registering new apps in Firebase and redoing the Google Sign-In setup.
- Minimum Android version is API 23; minimum iOS version is 15.0 — both
  required by the Firebase packages.

## Packages used

| Package           | Why                                      |
|-------------------|------------------------------------------|
| `firebase_core`   | Starts the Firebase SDK                  |
| `firebase_auth`   | Email/password accounts                  |
| `cloud_firestore` | The database                             |
| `google_sign_in`  | OAuth token for the Calendar API         |
| `http`            | The Calendar API requests                |
