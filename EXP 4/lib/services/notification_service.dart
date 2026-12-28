import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Result returned after initializing or checking the notification service.
class NotificationStatus {
  final bool initialized;
  final bool permissionGranted;
  final String message;

  const NotificationStatus({
    required this.initialized,
    required this.permissionGranted,
    required this.message,
  });
}

/// Dedicated local notification service for Experiment 4 (Notification Manager).
/// Uses `flutter_local_notifications` with a configured Android notification channel.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String channelId = 'ideasphere_exp4_channel';
  static const String channelName = 'IdeaSphere Notifications';
  static const String channelDescription =
      'Local notifications and idea reminders for Experiment 4.';

  static const int simpleNotificationId = 4001;
  static const int reminderNotificationId = 4002;
  static const int customNotificationBaseId = 4100;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  int _customIdCounter = 0;
  String? _lastPayload;
  String? _initError;

  final StreamController<String> _tappedPayloadController =
      StreamController<String>.broadcast();

  /// Stream emitting payloads whenever the user taps a local notification.
  Stream<String> get onNotificationTapped => _tappedPayloadController.stream;

  bool get isInitialized => _initialized;
  String? get lastPayload => _lastPayload;
  String? get initError => _initError;

  bool get isAndroidPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Initializes the local notification plugin and creates the Android channel.
  Future<NotificationStatus> initialize() async {
    if (_initialized) {
      final enabled = await areNotificationsEnabled();
      return NotificationStatus(
        initialized: true,
        permissionGranted: enabled,
        message: enabled
            ? 'Notification Manager is ready.'
            : 'Notification permission is not granted yet.',
      );
    }

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      final result = await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );

      _initialized = result ?? true;
      _initError = null;

      if (isAndroidPlatform) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDescription,
            importance: Importance.high,
          ),
        );
      }

      // Capture payload if the app was cold-launched by tapping a notification.
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        final payload = launchDetails?.notificationResponse?.payload;
        if (payload != null && payload.isNotEmpty) {
          _lastPayload = payload;
          _tappedPayloadController.add(payload);
        }
      }

      final enabled = await areNotificationsEnabled();
      return NotificationStatus(
        initialized: _initialized,
        permissionGranted: enabled,
        message: _initialized
            ? (enabled
                  ? 'Plugin initialized and ready to send notifications.'
                  : 'Plugin initialized. Grant permission to display alerts.')
            : 'Notification plugin returned false during initialization.',
      );
    } catch (e) {
      _initialized = false;
      _initError = e.toString();
      return NotificationStatus(
        initialized: false,
        permissionGranted: false,
        message: 'Initialization error: $e',
      );
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload ?? 'notification_tapped';
    _lastPayload = payload;
    _tappedPayloadController.add(payload);
  }

  /// Checks whether notifications are currently allowed for this app.
  Future<bool> areNotificationsEnabled() async {
    try {
      if (isAndroidPlatform) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await androidPlugin?.areNotificationsEnabled() ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Requests runtime notification permission (Android 13+ / iOS).
  Future<bool> requestPermission() async {
    try {
      if (!_initialized) {
        await initialize();
      }
      if (isAndroidPlatform) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidPlugin?.requestNotificationsPermission();
        if (granted != null) return granted;
        return await areNotificationsEnabled();
      }
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      _initError = e.toString();
      return false;
    }
  }

  NotificationDetails _buildDetails({
    String? bigText,
    String? subText,
    Importance importance = Importance.high,
    Priority priority = Priority.high,
  }) {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: importance,
      priority: priority,
      icon: '@mipmap/ic_launcher',
      subText: subText,
      styleInformation: bigText != null
          ? BigTextStyleInformation(bigText)
          : const DefaultStyleInformation(true, true),
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  Future<void> _ensureReady() async {
    if (!_initialized) {
      final status = await initialize();
      if (!status.initialized) {
        throw StateError(status.message);
      }
    }
    if (isAndroidPlatform) {
      final enabled = await areNotificationsEnabled();
      if (!enabled) {
        final granted = await requestPermission();
        if (!granted) {
          throw StateError(
            'Notification permission denied. Please enable notifications in Android settings.',
          );
        }
      }
    }
  }

  /// Sends a simple demonstration notification.
  Future<void> sendSimpleNotification() async {
    await _ensureReady();
    await _plugin.show(
      id: simpleNotificationId,
      title: 'IdeaSphere Notification',
      body: 'Hello from Experiment 4! Your Notification Manager is working.',
      notificationDetails: _buildDetails(subText: 'Simple Alert'),
      payload: 'simple_notification',
    );
  }

  /// Sends an idea reminder notification.
  Future<void> sendIdeaReminder({String? ideaTitle}) async {
    await _ensureReady();
    final body = (ideaTitle != null && ideaTitle.trim().isNotEmpty)
        ? 'Time to review and refine your idea: "$ideaTitle".'
        : 'Don\'t forget to review your saved ideas and capture new sparks today!';
    await _plugin.show(
      id: reminderNotificationId,
      title: '💡 Idea Reminder',
      body: body,
      notificationDetails: _buildDetails(
        bigText: body,
        subText: 'Idea Reminder',
      ),
      payload: 'idea_reminder',
    );
  }

  /// Sends a notification with user-provided custom title and message.
  Future<int> sendCustomNotification({
    required String title,
    required String message,
  }) async {
    await _ensureReady();
    final id = customNotificationBaseId + (_customIdCounter++ % 50);
    await _plugin.show(
      id: id,
      title: title.trim(),
      body: message.trim(),
      notificationDetails: _buildDetails(
        bigText: message.trim(),
        subText: 'Custom Alert',
      ),
      payload: 'custom:${title.trim()}',
    );
    return id;
  }
}
