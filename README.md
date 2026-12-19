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

### Outside the lectures, and why

| Thing | Why it is unavoidable |
|---|---|
| `ThemeData` sub-themes (`cardTheme`, `inputDecorationTheme`, `elevatedButtonTheme`) | Lecture 1 sets a theme with `primarySwatch`. Defining the card, text field and button styling once in `theme.dart` means the screens carry no styling of their own, which is less code, not more. |
| `Image.network` | The lectures cover `Image` and `BoxFit` but load pictures from assets. wger serves its exercise pictures over HTTPS, so they have to be fetched. Same widget, different constructor. |
| `showDatePicker` / `showTimePicker` | Picking a date. Both are `async` functions returning a `Future`, so they are used exactly the way the API lecture teaches `await`. |
| `TextField` | Text input. Lecture 1 lists text inputs as part of the framework. |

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

Pick your project and select **android** and **ios**. This writes the three
files the app needs:

| File | What it is |
|---|---|
| `lib/firebase_options.dart` | Project id, app ids and API keys, in Dart |
| `android/app/google-services.json` | The same thing for Android |
| `ios/Runner/GoogleService-Info.plist` | The same thing for iOS |

**None of the three is in this repository.** They are listed in
`.gitignore`, because the assignment says not to commit credentials. The
project will not compile until you run the command above — it is the one
required step.

`lib/firebase_options.example.dart` is committed instead, so you can see
exactly which values are expected before you generate your own.

### 5. Run

```bash
flutter run
```

Register an account, tap **Add a workout**, then **Exercise library** to pull
a real exercise in from wger.

---

## Packages used

| Package           | Why                                      |
|-------------------|------------------------------------------|
| `firebase_core`   | Starts the Firebase SDK                  |
| `firebase_auth`   | Email/password accounts                  |
| `cloud_firestore` | The database                             |
| `http`            | The wger API requests                    |
