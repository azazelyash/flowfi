import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/hive_service.dart';
import '../services/notification_service.dart';

class NotificationPreferencesState {
  final bool isDailyReminderEnabled;
  final bool isAutoSmsEnabled;

  const NotificationPreferencesState({
    this.isDailyReminderEnabled = true,
    this.isAutoSmsEnabled = true,
  });

  NotificationPreferencesState copyWith({
    bool? isDailyReminderEnabled,
    bool? isAutoSmsEnabled,
  }) {
    return NotificationPreferencesState(
      isDailyReminderEnabled: isDailyReminderEnabled ?? this.isDailyReminderEnabled,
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

  void initSettings() {
    final reminderEnabled =
        HiveService.settingsBox.get('daily_reminder_enabled', defaultValue: true) as bool;
    final smsEnabled =
        HiveService.settingsBox.get('auto_sms_enabled', defaultValue: true) as bool;
    state = NotificationPreferencesState(
      isDailyReminderEnabled: reminderEnabled,
      isAutoSmsEnabled: smsEnabled,
    );
  }

  Future<void> toggleDailyReminder(bool enabled) async {
    await HiveService.settingsBox.put('daily_reminder_enabled', enabled);
    state = state.copyWith(isDailyReminderEnabled: enabled);
    if (enabled) {
      await NotificationService.requestPermissions();
      await NotificationService.scheduleDailyReminder();
    } else {
      await NotificationService.cancelDailyReminder();
    }
  }

  Future<void> toggleAutoSms(bool enabled) async {
    await HiveService.settingsBox.put('auto_sms_enabled', enabled);
    state = state.copyWith(isAutoSmsEnabled: enabled);
  }
}

final notificationPreferencesProvider = StateNotifierProvider<
    NotificationPreferencesController, NotificationPreferencesState>((ref) {
  return NotificationPreferencesController();
});
