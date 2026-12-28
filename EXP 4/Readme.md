# Experiment 4 – Notification Manager

## 1. Experiment Title
Implementation of Local Notification Manager in Flutter using `flutter_local_notifications`.

## 2. Aim
To develop a Flutter mobile application that initializes the local notification manager, configures an Android notification channel, requests runtime notification permissions, and displays simple, reminder, and custom local notifications.

## 3. Algorithm
1. Add `flutter_local_notifications` to `pubspec.yaml`, declare `POST_NOTIFICATIONS` permission in `AndroidManifest.xml`, and enable core library desugaring in `android/app/build.gradle.kts`.
2. In `NotificationService`, initialize `FlutterLocalNotificationsPlugin` with `AndroidInitializationSettings('@mipmap/ic_launcher')` and a tap response handler (`onDidReceiveNotificationResponse`).
3. Create the Android notification channel (`ideasphere_exp4_channel`, `Importance.high`).
4. Check notification permission status (`areNotificationsEnabled`) and request runtime permission (`requestNotificationsPermission`) on Android 13+.
5. Capture cold-start notification payloads using `getNotificationAppLaunchDetails()`.
6. On the `Exp4NotificationsScreen` dashboard:
   - Display initialization, permission, and channel status.
   - Provide **Send Simple Notification** (ID `4001`).
   - Provide **Send Idea Reminder** (ID `4002`, BigText style).
   - Provide **Send Notification with Custom Content** (modal sheet accepting title and message, IDs `4100+`).
   - Track and display notification types tested and recent dispatch history.
7. Tapping a notification opens the application and emits its payload through `onNotificationTapped`.

## 4. Software Requirements
- Flutter SDK `3.50.2` (Dart `^3.14.2`)
- Android Studio / Visual Studio Code
- Android Emulator or Physical Android Device (for runtime notification testing)
- Packages:
  - `material_ui: ^1.12.0`
  - `cupertino_icons: ^1.0.8`
  - `flutter_local_notifications: ^23.2.0`

## 5. Program / Implementation Details
- `lib/services/notification_service.dart`: Singleton service wrapping `FlutterLocalNotificationsPlugin` (`v23.2.0` named-parameter API) with channel creation, runtime permission handling, safe error handling, payload stream, and methods for simple, reminder, and custom notifications.
- `lib/screens/exp4_notifications_screen.dart`: Modern notification dashboard with gradient header, live status indicators, permission request button, action cards, custom notification modal form, tested-types checklist, and dispatch log.
- `lib/theme/app_theme.dart`: IdeaSphere Material 3 visual theme.
- `lib/main.dart`: Minimal standalone entry point that initializes `NotificationService` and launches `Exp4NotificationsScreen`.
- `android/app/src/main/AndroidManifest.xml`: Includes `<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />`.
- `android/app/build.gradle.kts`: Enables `isCoreLibraryDesugaringEnabled = true` and adds `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`.

## 6. Output
- Notification dashboard displaying initialization and permission status.
- Triggers real Android local notifications for Simple, Reminder, and Custom alerts.
- Tracks tested notification types and recent dispatches.
- Tapping a notification opens the app and displays the tapped payload.
- Genuine screenshots will be placed inside `Screenshots/` once tested on an Android device or emulator.

## 7. Result
The Notification Manager experiment was implemented using `flutter_local_notifications` with proper Android channel configuration and runtime permission handling, passing `flutter analyze` with zero errors. Runtime verification on an Android device/emulator was not available in this environment.
