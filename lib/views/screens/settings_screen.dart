import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../controllers/audio_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/security_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile_model.dart';
import '../../services/backup_service.dart';
import '../modals/avatar_picker_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_currency_picker_modal.dart';
import '../widgets/custom_toast.dart';

class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final audioState = ref.watch(audioControllerProvider);
    final securityState = ref.watch(securityControllerProvider);

    final appVersionState = useState<String>('1.0.0 (1)');

    useEffect(() {
      PackageInfo.fromPlatform().then((info) {
        appVersionState.value = '${info.version} (${info.buildNumber})';
      }).catchError((_) {});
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
                  .fadeIn(duration: 350.ms)
                  .slideY(begin: 0.08, end: 0, duration: 350.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 24.h),

              // Section 1: Security & Biometrics
              _SectionHeader(title: 'SECURITY & PRIVACY'),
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

              SizedBox(height: 20.h),

              // Section 2: Preferences
              _SectionHeader(title: 'PREFERENCES'),
              SizedBox(height: 10.h),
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

              SizedBox(height: 20.h),

              // Section 3: Data & Offline Backup
              _SectionHeader(title: 'DATA & BACKUP'),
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
              ),

              SizedBox(height: 90.h),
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
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: AppColors.accentGreen.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.accentGreen, size: 18.sp),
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
