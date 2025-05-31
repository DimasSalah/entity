import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../../app/routes/app_pages.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  static DateTime? _lastNotificationTime;
  static const Duration _minimumNotificationInterval = Duration(seconds: 3);

  bool get isInitialized => _isInitialized;

  Future<void> initNotification() async {
    if (_isInitialized) return;

    //prepare the settings for the android
    const initSettingAndroid = AndroidInitializationSettings(
      '@drawable/launch_background',
    );

    //prepare the settings for the iOS
    const initSettingIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    //init settings
    const initSettings = InitializationSettings(
      android: initSettingAndroid,
      iOS: initSettingIOS,
    );

    //initialize the settings with callback for notification tap
    await notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap in foreground
        handleNotificationTap(response);
      },
    );

    _isInitialized = true;
  }

  // Handle notification tap
  void handleNotificationTap(NotificationResponse response) {
    // Navigate to alarm page
    Get.toNamed(Routes.HOME);
  }

  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel_id',
        'Daily Notifications',
        importance: Importance.max,
        priority: Priority.high,
        channelDescription: 'Daily Notifications Channel',
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
    String? payload,
  }) async {
    // Check if enough time has passed since the last notification
    final now = DateTime.now();
    if (_lastNotificationTime != null) {
      final timeSinceLastNotification = now.difference(_lastNotificationTime!);
      if (timeSinceLastNotification < _minimumNotificationInterval) {
        return; // Skip showing notification if it's too soon
      }
    }

    // Update last notification time
    _lastNotificationTime = now;

    await notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails(),
      payload: payload ?? 'alarm_notification',
    );
  }
}
