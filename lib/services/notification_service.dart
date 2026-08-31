import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  const NotificationService._();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings: initSettings);
  }

  static Future<void> requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  static Future<void> showDraftNotification({
    required String merchant,
    required double amount,
    required String currencySymbol,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'flowfi_draft_alerts',
      'SMS Draft Alerts',
      channelDescription: 'Alerts when a new bank SMS draft is auto-detected',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Flowfi SMS Draft Detected 📩',
      body:
          'Auto-logged $currencySymbol${amount.toStringAsFixed(0)} at $merchant. Tap to review.',
      notificationDetails: details,
    );
  }

  static Future<void> showBudgetCapAlertNotification({
    required String categoryName,
    required double spent,
    required double limit,
    required String currencySymbol,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'flowfi_budget_alerts',
      'Budget Limit Alerts',
      channelDescription: 'Alerts when category spending cap is reached',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id: categoryName.hashCode,
      title: '⚠️ Budget Cap Reached!',
      body:
          'You reached $currencySymbol${spent.toStringAsFixed(0)} of $currencySymbol${limit.toStringAsFixed(0)} cap on $categoryName.',
      notificationDetails: details,
    );
  }

  /// Schedules a recurring daily notification for expense logging.
  static Future<void> scheduleDailyReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'flowfi_eod_reminders',
      'Daily Reminders',
      channelDescription: 'Daily 9:00 PM expense logging reminder',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.cancel(id: 101);

    await _notifications.periodicallyShow(
      id: 101,
      title: 'Flowfi Daily Reminder 🌙',
      body: 'Have you logged all your expenses today? Tap to record your spending.',
      repeatInterval: RepeatInterval.daily,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Cancels the scheduled daily 9:00 PM reminder notification.
  static Future<void> cancelDailyReminder() async {
    await _notifications.cancel(id: 101);
  }
}
