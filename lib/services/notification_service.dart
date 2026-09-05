import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';

class NotificationService {
  const NotificationService._();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimeZone));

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

  static Future<void> showDailyCapExceededNotification({
    required double spent,
    required double limit,
    required String currencySymbol,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'flowfi_daily_cap_alerts',
      'Daily Spending Cap Alerts',
      channelDescription: 'Alerts when overall daily spending limit is exceeded',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id: 9999,
      title: '🚨 Daily Spending Cap Exceeded!',
      body:
          'You spent $currencySymbol${spent.toStringAsFixed(0)} today, exceeding your set daily limit of $currencySymbol${limit.toStringAsFixed(0)}.',
      notificationDetails: details,
    );
  }

  static const int dailyReminderHour = 21; // 9:00 PM
  static const int dailyReminderMinute = 0; // 00 minutes

  /// Returns the exact next 9:00 PM (21:00) DateTime instance.
  static DateTime getNext9PmReminderTime() {
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      dailyReminderHour,
      dailyReminderMinute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// Schedules a recurring daily 9:00 PM notification if no transactions were logged today.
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

    final hasLoggedToday = _checkIfTransactionLoggedToday();
    if (hasLoggedToday) {
      // User has already logged spending today — skip reminder!
      return;
    }

    final nextReminderDate = getNext9PmReminderTime();

    try {
      await _notifications.zonedSchedule(
        id: 101,
        title: 'Flowfi Daily Reminder 🌙',
        body:
            'No expenses logged today! Have you spent anything today? Tap to record.',
        scheduledDate: tz.TZDateTime.from(nextReminderDate, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Fallback to inexact scheduling if exact alarm permission is restricted
      await _notifications.zonedSchedule(
        id: 101,
        title: 'Flowfi Daily Reminder 🌙',
        body:
            'No expenses logged today! Have you spent anything today? Tap to record.',
        scheduledDate: tz.TZDateTime.from(nextReminderDate, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  static bool _checkIfTransactionLoggedToday() {
    try {
      if (!Hive.isBoxOpen('transactions')) return false;
      final box = Hive.box<TransactionModel>('transactions');
      final now = DateTime.now();
      return box.values.any((tx) =>
          tx.date.year == now.year &&
          tx.date.month == now.month &&
          tx.date.day == now.day &&
          tx.status == TransactionStatus.confirmed);
    } catch (_) {
      return false;
    }
  }

  /// Cancels the scheduled daily 9:00 PM reminder notification.
  static Future<void> cancelDailyReminder() async {
    await _notifications.cancel(id: 101);
  }
}
