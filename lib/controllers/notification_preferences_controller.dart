import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../data/datasources/hive_service.dart';
import '../services/notification_service.dart';

class NotificationPreferencesState {
  final bool isDailyReminderEnabled;
  final bool isAutoSmsEnabled;

  const NotificationPreferencesState({
    this.isDailyReminderEnabled = false,
    this.isAutoSmsEnabled = false,
  });

  NotificationPreferencesState copyWith({
    bool? isDailyReminderEnabled,
    bool? isAutoSmsEnabled,
  }) {
    return NotificationPreferencesState(
      isDailyReminderEnabled:
          isDailyReminderEnabled ?? this.isDailyReminderEnabled,
      isAutoSmsEnabled: isAutoSmsEnabled ?? this.isAutoSmsEnabled,
    );
  }
}

class NotificationPreferencesController
    extends StateNotifier<NotificationPreferencesState> {
  NotificationPreferencesController()
      : super(const NotificationPreferencesState()) {
    initSettings();
  }

  Future<void> initSettings() async {
    final smsStatus = await Permission.sms.isGranted;
    final notifStatus = await Permission.notification.isGranted;

    final savedReminder =
        HiveService.settingsBox.get('daily_reminder_enabled') as bool?;
    final savedSms =
        HiveService.settingsBox.get('auto_sms_enabled') as bool?;

    // If permission is not granted, feature is disabled by default!
    final isReminderOn = (savedReminder ?? notifStatus) && notifStatus;
    final isSmsOn = (savedSms ?? smsStatus) && smsStatus;

    state = NotificationPreferencesState(
      isDailyReminderEnabled: isReminderOn,
      isAutoSmsEnabled: isSmsOn,
    );
  }

  Future<bool> toggleDailyReminder(bool enabled) async {
    if (enabled) {
      await NotificationService.requestPermissions();
      final isGranted = await Permission.notification.isGranted;
      if (!isGranted) {
        await HiveService.settingsBox.put('daily_reminder_enabled', false);
        state = state.copyWith(isDailyReminderEnabled: false);
        return false;
      }
      try {
        await NotificationService.scheduleDailyReminder();
      } catch (_) {}
    } else {
      await NotificationService.cancelDailyReminder();
    }

    await HiveService.settingsBox.put('daily_reminder_enabled', enabled);
    state = state.copyWith(isDailyReminderEnabled: enabled);
    return enabled;
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    await HiveService.settingsBox.put('daily_reminder_enabled', enabled);
    if (enabled) {
      try {
        await NotificationService.scheduleDailyReminder();
      } catch (_) {}
    } else {
      await NotificationService.cancelDailyReminder();
    }
    state = state.copyWith(isDailyReminderEnabled: enabled);
  }

  Future<bool> toggleAutoSms(bool enabled) async {
    if (enabled) {
      final status = await Permission.sms.request();
      if (!status.isGranted) {
        await HiveService.settingsBox.put('auto_sms_enabled', false);
        state = state.copyWith(isAutoSmsEnabled: false);
        return false;
      }
    }
    await HiveService.settingsBox.put('auto_sms_enabled', enabled);
    state = state.copyWith(isAutoSmsEnabled: enabled);
    return enabled;
  }

  Future<void> setAutoSmsEnabled(bool enabled) async {
    await HiveService.settingsBox.put('auto_sms_enabled', enabled);
    state = state.copyWith(isAutoSmsEnabled: enabled);
  }
}

final notificationPreferencesProvider = StateNotifierProvider<
    NotificationPreferencesController, NotificationPreferencesState>((ref) {
  return NotificationPreferencesController();
});
