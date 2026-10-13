import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/audio_controller.dart';
import '../../controllers/bank_balance_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/daily_cap_controller.dart';
import '../../controllers/notification_preferences_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/security_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile_model.dart';
import '../../services/backup_service.dart';
import '../modals/avatar_picker_modal.dart';
import '../modals/daily_cap_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_currency_picker_modal.dart';
import '../widgets/custom_toast.dart';
import 'categories_screen.dart';
import 'draft_transactions_screen.dart';
import 'net_balance_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_and_conditions_screen.dart';

class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final audioState = ref.watch(audioControllerProvider);
    final securityState = ref.watch(securityControllerProvider);
    final notifPrefs = ref.watch(notificationPreferencesProvider);
    final dailyCap = ref.watch(dailyCapProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final bankSyncState = ref.watch(bankBalanceSyncProvider);

    final appVersionState = useState<String>('1.0.0');

    useEffect(() {
      PackageInfo.fromPlatform().then((info) {
        appVersionState.value = info.version;
      }).catchError((_) {});
      ref.read(notificationPreferencesProvider.notifier).initSettings();
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Title & Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings & Profile',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Data control, security and app preferences',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.08, end: 0, duration: 300.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // User Profile Card
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                ),
                child: Row(
                  children: [
                    // Avatar SVG
                    Container(
                      width: 52.r,
                      height: 52.r,
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.accentGreen.withOpacity(0.4), width: 1.w),
                      ),
                      child: SvgPicture.asset(
                        profile.avatarAsset,
                        fit: BoxFit.contain,
                        placeholderBuilder: (_) => Icon(Icons.person_rounded, color: AppColors.accentGreen, size: 28.sp),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.displayName.isNotEmpty ? profile.displayName : profile.username,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            (profile.email != null && profile.email!.isNotEmpty)
                                ? profile.email!
                                : profile.username,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BouncyPressable(
                      onTap: () => AvatarPickerModal.show(context),
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.cardBorder, width: 1.w),
                        ),
                        child: Icon(Icons.edit_rounded, color: AppColors.accentGreen, size: 18.sp),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 350.ms, delay: 60.ms)
                  .slideY(begin: 0.08, end: 0, duration: 350.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 24.h),

              // Section 1: Security & Biometrics
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'SECURITY & PRIVACY'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Biometric / Passcode Lock',
                    subtitle: securityState.canCheckBiometrics
                        ? 'Require FaceID / Fingerprint / PIN to open'
                        : 'Device biometrics unavailable',
                    trailing: Switch.adaptive(
                      value: securityState.isBiometricEnabled,
                      activeColor: AppColors.incomeGreen,
                      onChanged: (val) {
                        ref.read(securityControllerProvider.notifier).toggleBiometrics(val);
                      },
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 380.ms, delay: 120.ms)
                  .slideY(begin: 0.08, end: 0, duration: 380.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // Section 2: Preferences
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'PREFERENCES'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.account_balance_rounded,
                    iconColor: AppColors.incomeGreen,
                    title: 'Lifetime Net Balance & Wealth',
                    subtitle: 'View historical money remaining & savings rate across all time',
                    onTap: () => NetBalanceScreen.navigate(context),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.grid_view_rounded,
                    iconColor: AppColors.primary,
                    title: 'Categories & Budgets',
                    subtitle: 'Manage spending categories, limits and icon customisations',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.monetization_on_rounded,
                    title: 'Primary Currency',
                    subtitle: '${ref.watch(currencyControllerProvider).symbol} (${ref.watch(currencyControllerProvider).code}) • Tap to change',
                    onTap: () => CustomCurrencyPickerModal.show(context),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.volume_up_rounded,
                    title: 'Audio Chime Feedback',
                    subtitle: 'Play subtle sound when logging transactions',
                    trailing: Switch.adaptive(
                      value: audioState.isEnabled,
                      activeColor: AppColors.incomeGreen,
                      onChanged: (val) {
                        ref.read(audioControllerProvider.notifier).toggleAudio(val);
                      },
                    ),
                  ),

                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.shield_outlined,
                    iconColor: dailyCap > 0 ? AppColors.accentGreen : AppColors.textSecondary,
                    title: 'Daily Spending Cap',
                    subtitle: dailyCap > 0
                        ? '$currencySymbol${dailyCap.toStringAsFixed(0)} / day cap set • Tap to modify'
                        : 'Not set • Alert & red widget text when cap exceeded',
                    onTap: () => DailyCapModal.show(
                      context,
                      currentCap: dailyCap,
                      currencySymbol: currencySymbol,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 180.ms)
                  .slideY(begin: 0.08, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // Section 3: SMS & Notifications
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'SMS & NOTIFICATIONS'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.sms_rounded,
                    title: 'Auto-Detect Bank SMS',
                    subtitle: 'Auto-parse debit & credit SMS into pending drafts',
                    trailing: Switch.adaptive(
                      value: notifPrefs.isAutoSmsEnabled,
                      activeColor: AppColors.incomeGreen,
                      onChanged: (val) async {
                        final success = await ref
                            .read(notificationPreferencesProvider.notifier)
                            .toggleAutoSms(val);
                        if (context.mounted) {
                          CustomToast.show(
                            context,
                            message: success
                                ? 'Auto bank SMS detection enabled'
                                : 'SMS permission is required to auto-detect bank SMS',
                            icon: success
                                ? Icons.sms_rounded
                                : Icons.cancel_rounded,
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.sync_rounded,
                    title: 'Bank Balance Verification',
                    subtitle: 'Check SMS available balance against tracker net balance & alert on diff',
                    trailing: Switch.adaptive(
                      value: bankSyncState.isSyncEnabled,
                      activeColor: AppColors.incomeGreen,
                      onChanged: (val) async {
                        await ref.read(bankBalanceSyncProvider.notifier).setSyncEnabled(val);
                        if (context.mounted) {
                          CustomToast.show(
                            context,
                            message: val
                                ? 'Bank balance verification enabled'
                                : 'Bank balance verification disabled',
                            icon: val ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.notifications_active_rounded,
                    title: 'Daily 9:00 PM Reminder',
                    subtitle: 'Send end-of-day notification to record spending',
                    trailing: Switch.adaptive(
                      value: notifPrefs.isDailyReminderEnabled,
                      activeColor: AppColors.incomeGreen,
                      onChanged: (val) async {
                        final success = await ref
                            .read(notificationPreferencesProvider.notifier)
                            .toggleDailyReminder(val);
                        if (context.mounted) {
                          CustomToast.show(
                            context,
                            message: success
                                ? 'Daily 9:00 PM reminder enabled'
                                : 'Notification permission is required for reminders',
                            icon: success
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_off_rounded,
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.manage_search_rounded,
                    title: 'Scan Bank SMS Now',
                    subtitle: 'Scan inbox manually to import any unlogged bank SMS',
                    onTap: () async {
                      final count = await ref
                          .read(transactionControllerProvider.notifier)
                          .scanSmsDrafts(
                            categories: ref.read(categoryControllerProvider),
                            currencySymbol: ref.read(currencySymbolProvider),
                          );
                      if (context.mounted) {
                        if (count == null) {
                          CustomToast.show(
                            context,
                            message: 'SMS permission is required to scan inbox',
                            icon: Icons.cancel_rounded,
                            iconColor: AppColors.expenseRed,
                          );
                        } else {
                          CustomToast.show(
                            context,
                            message: count > 0
                                ? 'Discovered $count new SMS expense drafts!'
                                : 'No new bank SMS transactions found',
                            icon: count > 0
                                ? Icons.mark_email_unread_rounded
                                : Icons.check_circle_outline_rounded,
                            iconColor: count > 0
                                ? AppColors.accentGreen
                                : AppColors.textSecondary,
                          );
                        }
                      }
                    },
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.mark_email_unread_rounded,
                    title: 'Pending SMS Drafts (${ref.watch(transactionControllerProvider).draftTransactions.length})',
                    subtitle: 'Review & approve auto-detected bank SMS drafts',
                    onTap: () => DraftTransactionsScreen.navigate(context),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 420.ms, delay: 240.ms)
                  .slideY(begin: 0.08, end: 0, duration: 420.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // Section 4: Data & Offline Backup
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'DATA & BACKUP'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.upload_file_rounded,
                    title: 'Export JSON Backup Snapshot',
                    subtitle: 'Full offline snapshot of your transactions & categories',
                    onTap: () async {
                      final path = await BackupService.exportBackupJson();
                      if (path != null && context.mounted) {
                        CustomToast.show(
                          context,
                          message: 'Backup snapshot ready for sharing!',
                          icon: Icons.check_circle_rounded,
                        );
                      }
                    },
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.download_rounded,
                    title: 'Import JSON Backup Snapshot',
                    subtitle: 'Restore database from a saved snapshot file',
                    onTap: () async {
                      final success = await BackupService.importBackupJson();
                      if (context.mounted) {
                        CustomToast.show(
                          context,
                          message: success
                              ? 'Database snapshot restored successfully!'
                              : 'Import cancelled or failed',
                          icon: success
                              ? Icons.check_circle_rounded
                              : Icons.error_outline_rounded,
                          iconColor: success ? AppColors.accentGreen : AppColors.expenseRed,
                        );
                      }
                    },
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.table_chart_rounded,
                    title: 'Export CSV Report',
                    subtitle: 'Generate spreadsheet report for Excel or Sheets',
                    onTap: () async {
                      await BackupService.exportCsvReport();
                    },
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 440.ms, delay: 300.ms)
                  .slideY(begin: 0.08, end: 0, duration: 440.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // Section 5: Support & Feedback
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'SUPPORT & FEEDBACK'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.bug_report_rounded,
                    iconColor: AppColors.expenseRed,
                    title: 'Report a Problem',
                    subtitle: 'Mail feedback or issues to azazel.yash@gmail.com',
                    onTap: () async {
                      final emailUri = Uri(
                        scheme: 'mailto',
                        path: 'azazel.yash@gmail.com',
                        queryParameters: {
                          'subject': 'Flowfi Issue Report / Feedback',
                          'body': 'Hi Yash,\n\nI encountered an issue or have feedback regarding Flowfi:\n\n',
                        },
                      );
                      try {
                        final launched = await launchUrl(
                          emailUri,
                          mode: LaunchMode.externalApplication,
                        );
                        if (!launched && context.mounted) {
                          CustomToast.show(
                            context,
                            message: 'Contact email: azazel.yash@gmail.com',
                            icon: Icons.email_rounded,
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          CustomToast.show(
                            context,
                            message: 'Contact email: azazel.yash@gmail.com',
                            icon: Icons.email_rounded,
                          );
                        }
                      }
                    },
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 460.ms, delay: 360.ms)
                  .slideY(begin: 0.08, end: 0, duration: 460.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 20.h),

              // Section 6: Legal & Privacy
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'LEGAL & PRIVACY'),
                  SizedBox(height: 10.h),
                  _SettingTile(
                    icon: Icons.shield_rounded,
                    iconColor: AppColors.incomeGreen,
                    title: 'Privacy Policy',
                    subtitle: '100% offline data handling & privacy commitments',
                    onTap: () => PrivacyPolicyScreen.navigate(context),
                  ),
                  SizedBox(height: 8.h),
                  _SettingTile(
                    icon: Icons.gavel_rounded,
                    iconColor: AppColors.primaryMint,
                    title: 'Terms & Conditions',
                    subtitle: 'User license, financial disclaimers & usage rules',
                    onTap: () => TermsAndConditionsScreen.navigate(context),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 480.ms, delay: 400.ms)
                  .slideY(begin: 0.08, end: 0, duration: 480.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 32.h),

              // Developer Credit Footer & Version Display
              Center(
                child: Column(
                  children: [
                    Text(
                      'Flowfi v${appVersionState.value}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Made with ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.sp,
                          ),
                        ),
                        Icon(Icons.favorite_rounded, color: AppColors.expenseRed, size: 14.sp),
                        Text(
                          ' by Yash Vishwakarma',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 440.ms)
                  .slideY(begin: 0.08, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 110.h + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeIconColor = iconColor ?? AppColors.accentGreen;

    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Row(
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: activeIconColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: activeIconColor, size: 18.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (onTap != null && trailing == null)
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20.sp),
          ],
        ),
      ),
    );
  }
}
