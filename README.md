# FocusFlow

FocusFlow is a companion for deep work: a focus timer, a task list, and streaks that show whether the habit is sticking.

## Architecture

The app is a Flutter project (Dart, Material 3) organized feature-first:

- `lib/core` bootstraps Firebase, defines the Material 3 theme, and owns routing.
- `lib/features/auth`, `tasks`, `focus`, `stats`, and `settings` each split into `data`, `domain`, and `presentation`.
- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) holds dependencies and auth state.
- [go_router](https://pub.dev/packages/go_router) drives the focus, tasks, stats, and settings shell, plus the account route.
- Signed-in data lives in Cloud Firestore under `users/{uid}` (`tasks`, `sessions`, `stats`, `settings`).

## Firebase

Firebase project:

| | |
| --- | --- |
| Display name | `focusflow-app` |
| Project ID | `focusflow-app-madhav27306` |
| Android package | `com.focusflow.focusflow` |
| iOS bundle ID | `com.focusflow.focusflow` |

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

## Getting started

```sh
flutter pub get
flutter run
```

Android and iOS are the configured Firebase platforms. Sign in with the Firebase CLI (`firebase login`) before deploying rules or re-running `flutterfire configure`.
