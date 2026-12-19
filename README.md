# Workout Logger

A Flutter app for planning and tracking gym sessions. You schedule a workout,
mark it done when you finish, and see how many hours you have trained.
Workouts are stored in **Cloud Firestore**, accounts use **Firebase
Authentication**, and the app talks to the **wger exercise database** over
HTTPS so you can build a session from real exercises.

Final project for Mobile Application Development.

---

## Main features

- **Sign up / sign in** with email and password (Firebase Authentication)
- **Plan a workout** — name, focus (chest, legs, …), notes, date and time,
  duration, intensity (light / moderate / hard)
- **Exercise library** — browse real exercises by body part from the wger
  API and tap one to fill in the workout
- **Tick a session off** when it is done, long press to delete
- **Filters**: Planned, Today, Missed, Done
- **Training summary** — planned / missed / done counts, completion bar,
  and total hours trained
- **Training summary** on the home screen — planned, missed and done counts
  with a completion bar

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
| `scheduledFor`    | number    | When you plan to train, milliseconds since epoch (nullable) |
| `durationMinutes` | number    | How long the session lasts        |
| `intensity`       | string    | `light`, `moderate` or `hard`     |
| `isCompleted`     | bool      | Finished or not                   |

Reads use `get()`, which returns a `Future` — the screen awaits it in
`initState()` and calls `setState()` with the result, exactly the pattern
from the API lecture.

Security rules are in [`firestore.rules`](firestore.rules).

---

## API — wger exercise database

A public REST API, no key and no sign-in. Used to browse real exercises.

| What                       | Request                                                      |
|----------------------------|--------------------------------------------------------------|
| Exercises in a category    | `GET https://wger.de/api/v2/exerciseinfo/?category=11&limit=40&format=json` |

- The response is nested: each exercise holds a `category` object, an
  `equipment` list and a `translations` list with one entry per language.
- `Exercise.fromMap()` walks those lists and keeps the English name
  (`language == 2`), the category, the equipment and the first image.
- Exercise pictures are shown with `Image.network` inside `ClipRRect` and
  `AspectRatio`.

Lives in
[`lib/services/exercise_service.dart`](lib/services/exercise_service.dart)
and [`lib/models/exercise.dart`](lib/models/exercise.dart).

Exercise data and images come from [wger](https://wger.de) and are licensed
CC-BY-SA.

---

## Object oriented programming

| Principle         | Where                                                                       |
|-------------------|-----------------------------------------------------------------------------|
| **Abstraction**   | `TrainingItem` is an abstract class. It declares `title` and `subtitle` without writing them, so it can never be created on its own. |
| **Inheritance**   | `Workout extends TrainingItem` and `Exercise extends TrainingItem`. Both get `id` for free. |
| **Polymorphism**  | Both subclasses override the same two members their own way. `Workout.subtitle` is its muscle group; `Exercise.subtitle` joins the category and the equipment. Same name, different behaviour. |
| **Encapsulation** | `Workout` keeps `_isCompleted` private and exposes it through `isCompleted`, `markCompleted()` and `markNotCompleted()`. `WorkoutRepository` hides every Firestore call behind `add` / `update` / `delete`, and `ExerciseService` hides the HTTP request. The screens never touch Firebase or `http` directly. |

Why `TrainingItem` is the right abstraction here: a planned workout and an
exercise from the library are both *a training thing with a name and a line
of detail under it*. That is exactly what the parent declares, which is why
both list screens are written the same way.

| Class                   | Purpose                                                        |
|-------------------------|-----------------------------------------------------------------|
| `TrainingItem`          | Abstract parent of the two data models                          |
| `Workout`               | One session; knows `isMissed` and `isToday` itself              |
| `Exercise`              | One exercise from the wger API                                  |
| `AuthService`           | Wraps Firebase Authentication                                   |
| `WorkoutRepository`     | All Cloud Firestore reads and writes                            |
| `ExerciseService`       | All wger HTTP requests                                          |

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
| OOP | `List`, `Map`, `List<Map>` | Firestore documents and the wger JSON |
| OOP | abstract class + abstract method | `TrainingItem` |
| OOP | encapsulation (`_` private field + getter + method) | `Workout._isCompleted`, `markCompleted()` |
| OOP | inheritance (`extends`) | `Workout` and `Exercise` extend `TrainingItem` |
| OOP | polymorphism (`@override`) | both subclasses override `title`, `startsAt`, `toMap()` |
| OOP | constructors | every model and widget |
| API | what an API is, request / response, JSON | `exercise_service.dart` |
| API | `jsonDecode` | parsing the wger response |
| OOP | `List<Map>` | `Exercise.fromMap()` walks the nested `translations` and `equipment` lists |
| 3 | `ClipRRect`, `AspectRatio`, `BoxFit` | exercise pictures in the library |
| API | `async` / `await` / `Future` | every database and network call |
| API | widget lifecycle `initState()` / `build()` | every `StatefulWidget` |

### Outside the lectures, and why

Everything below was checked against the six lecture PDFs. These are the only
things in `lib/` that the lectures do not cover, and the reason for each.

| Thing | Why |
|---|---|
| `firebase_core`, `firebase_auth`, `cloud_firestore` | The assignment requires a working database and accounts. No database was covered in the lectures. |
| `http` | The assignment requires a real API call. |
| `try` / `catch` | Any call that leaves the phone can fail. The API lecture teaches `await` but not what to do when the request fails, and an app that ignores that just freezes. |
| `.timeout(...)` / `TimeoutException` | A Firestore write waits for the server to acknowledge it. Without a deadline the save button hangs for ever with no error. |
| `TextField` and `TextEditingController` | Typing the workout name, focus and notes. The controller is how you read what was typed. |
| `showDatePicker` / `showTimePicker` | Picking the date and time. Both are `async` functions returning a `Future`, so they are used exactly the way the API lecture teaches `await`. |
| `AlertDialog` / `showDialog` | The "Delete workout?" confirmation on long press. Deleting without asking first is worse. |
| `ThemeData` sub-themes (`cardTheme`, `inputDecorationTheme`, `elevatedButtonTheme`, ...) | Lecture 1 sets a theme with `primarySwatch`. Defining the card, text field and button styling once in `theme.dart` means no screen carries styling of its own, which is less code, not more. |
| `Image.network` | The lectures cover `Image` and `BoxFit` but load from assets. wger serves its exercise pictures over HTTPS. Same widget, different constructor. |
| `ListView(scrollDirection: Axis.horizontal)` | The category strip in the exercise library. `ListView` is Lecture 2; only the direction is new. |
| `GridView.count(shrinkWrap: true, physics: NeverScrollableScrollPhysics())` | `GridView.count` is Lecture 3. The two extra settings are what let a grid sit inside a screen that already scrolls. |
| Null safety (`String?`, `!`, `??`) | Required by every modern version of Dart. The lectures' examples predate it. |

Two things that looked like they were outside the lectures were replaced
rather than kept: `SizedBox` became `Container` (Lecture 2) and `IconButton`
became `TextButton` with an `Icon` inside (Lecture 4).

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
  theme.dart                      colours and widget styling, defined once
  models/
    training_item.dart            abstract parent class
    workout.dart                  Workout model
    exercise.dart                 wger exercise model
  services/
    auth_service.dart             Firebase Authentication
    workout_repository.dart       Cloud Firestore
    exercise_service.dart         wger exercise REST API
  screens/
    login_screen.dart             sign in / register
    home_screen.dart              dashboard, stats, menu
    workouts_screen.dart          list, filters, complete, delete
    workout_form_screen.dart      add / edit a workout
    exercise_browse_screen.dart   browse exercises from wger
    profile_screen.dart           account, totals, sign out
```

### How the data flows

```
initState() -> WorkoutRepository.getWorkouts()  (await)
            -> Workout.fromMap() for each document
            -> setState() -> build() redraws the list
```

```
Exercise library -> ExerciseService.getExercises()  (HTTPS GET + jsonDecode)
                 -> Exercise.fromMap() for each result
                 -> setState() -> build() redraws the list
                 -> Navigator.pop(context, exercise) fills the form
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

### 5. Run

```bash
flutter run
```

Register an account, tap **Add a workout**, then **Exercise library** to pull
a real exercise in from wger.

---

## Notes

- `google-services.json` and `GoogleService-Info.plist` are **not** committed.
  Each developer generates their own with `flutterfire configure`.
- The bundle identifier is still `com.studenttasks.studentTaskManager`,
  because the Firebase apps were registered against it. Changing it means
  registering new apps in Firebase.
- Minimum Android version is API 23; minimum iOS version is 15.0 — both
  required by the Firebase packages.

## Packages used

| Package           | Why                                      |
|-------------------|------------------------------------------|
| `firebase_core`   | Starts the Firebase SDK                  |
| `firebase_auth`   | Email/password accounts                  |
| `cloud_firestore` | The database                             |
| `http`            | The wger API requests                    |
