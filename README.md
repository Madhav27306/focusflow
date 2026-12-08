# FocusFlow

FocusFlow is a companion for deep work: a focus timer, a task list, and streaks that show whether the habit is sticking.

## Features

- Email and password sign-up and sign-in, plus an anonymous guest session.
- Today: a live task list (add, complete, swipe to delete) and a streak that follows Firestore.
- Focus: 15, 25, or 50 minute sessions. The countdown is anchored to an end time, with pause, resume, and abandon. Completing a session writes `users/{uid}/sessions` and updates the streak in one transaction.
- Stats: a weekly bar chart of focused minutes per day, plus total sessions, total focus minutes, and the current and longest streak.
- Settings: edit the display name (stored on `users/{uid}`), pick a default focus length (stored on the device), sign out, or delete the Firestore documents under your user.

## Architecture

```
FocusFlowApp
  Material 3 theme
  Riverpod
  go_router
    /welcome  /splash
    shell: Today | Focus | Stats | Settings
        |
        v
features/{auth,tasks,focus,stats,settings}
  presentation  screens and widgets
  domain        Task, TimerEngine, Streak, WeeklyFocus
  data          Firestore repositories, on-device focus length
        |
        +--> Firebase Auth
        +--> Cloud Firestore  users/{uid}
        |      displayName, currentStreak, longestStreak,
        |      totalFocusMinutes, lastSessionDay
        |      tasks/{taskId}
        |      sessions/{sessionId}
        +--> SharedPreferences  default focus length
```

`TimerEngine` and `applyCompletedSession` are pure Dart. Widgets only render a snapshot or send a completed session to the repository. The weekly chart is computed from the session stream, not from a stored aggregate.

## Firebase

| | |
| --- | --- |
| Display name | `focusflow-app` |
| Project ID | `focusflow-app-madhav27306` |
| Android package | `com.focusflow.focusflow` |
| iOS bundle ID | `com.focusflow.focusflow` |
| Console | https://console.firebase.google.com/project/focusflow-app-madhav27306/overview |

The project ID `focusflow-app` is already taken on Firebase, so this app uses `focusflow-app-madhav27306` with the display name `focusflow-app`.

FlutterFire generated and this repo commits:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `firebase.json`

`firestore.rules` allows a signed-in user to read and write only their own `users/{uid}` document and everything under it. Deploy them with:

```sh
firebase deploy --only firestore:rules
```

In the Firebase console, enable **Email/Password** and **Anonymous** under Authentication. Until those providers are on, sign-in shows “That sign-in method is not enabled yet.”

Sign in with the Firebase CLI (`firebase login`) before deploying rules or re-running `flutterfire configure`.

## How to run

```sh
flutter pub get
flutter run
flutter test
flutter analyze
flutter build ios --no-codesign
flutter build apk --debug
```

Android and iOS are the configured Firebase platforms. An Android SDK with platform 36, build-tools 36, and NDK `28.2.13676358` is required for the debug APK. The unsigned iOS build produces `build/ios/iphoneos/Runner.app`.

## Screenshots

Captures are not checked in yet. Add them under `docs/screenshots/`:

- `docs/screenshots/today.png` — greeting, streak, task list, Start Focus
- `docs/screenshots/focus.png` — duration selector and progress ring
- `docs/screenshots/stats.png` — weekly bars and summary cards
- `docs/screenshots/settings.png` — display name, default length, sign out, delete data
