import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static Future<void> navigate(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary, size: 22.sp),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Privacy Badge Banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: AppColors.incomeGreen.withOpacity(0.4),
                    width: 1.w,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: AppColors.incomeGreen.withOpacity(0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.shield_rounded,
                          color: AppColors.incomeGreen, size: 24.sp),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '100% Offline & On-Device',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Your financial data never leaves your device. No cloud sync, zero telemetry.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              const _LegalSection(
                number: '1',
                title: 'Overview & Privacy Commitment',
                content:
                    'Flowfi ("Application") is designed from the ground up as a privacy-first, offline-first personal financial management tool. We believe your spending habits, bank transactions, and personal budget numbers belong solely to you. Flowfi operates completely offline without requiring user registration, cloud sync, or external backend servers.',
              ),

              const _LegalSection(
                number: '2',
                title: 'On-Device SMS Auto-Detection',
                content:
                    'When SMS permission is granted, Flowfi scans incoming and inbox financial SMS messages strictly on your device memory to detect bank debit and credit notifications. All regex parsing, merchant identification, and draft generation occur 100% locally. Message text is never stored permanently as raw SMS or transmitted to any external server or third party.',
              ),

              const _LegalSection(
                number: '3',
                title: 'Local Storage & Data Ownership',
                content:
                    'All transaction records, category limits, currency preferences, and profile data are stored in an encrypted local database (Hive) on your physical device. You maintain full ownership of your data at all times. You can export complete JSON or CSV snapshot backups of your data at any time via the Settings screen.',
              ),

              const _LegalSection(
                number: '4',
                title: 'Permissions Required & Purpose',
                content:
                    '• READ_SMS / RECEIVE_SMS: Used exclusively to auto-parse bank debit/credit messages into pending expense drafts.\n'
                    '• POST_NOTIFICATIONS: Used to trigger local daily 9:00 PM reminders and SMS draft notifications.\n'
                    '• USE_BIOMETRIC: Used for device-level biometric lock (Face ID / Fingerprint) to secure local app access.',
              ),

              const _LegalSection(
                number: '5',
                title: 'Third-Party Analytics & Tracking',
                content:
                    'Flowfi contains zero third-party analytics trackers, advertising SDKs, profiling tools, or remote telemetry. We do not collect device identifiers, location data, or behavioral metrics.',
              ),

              const _LegalSection(
                number: '6',
                title: 'Policy Updates & Contact',
                content:
                    'This Privacy Policy is effective as of August 2026. Any updates to this policy will be included directly within future app updates. For support or privacy questions, contact yash@flowfi.app.',
              ),

              SizedBox(height: 30.h),
            ],
          ).animate().fadeIn(duration: 300.ms),
        ),
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  final String number;
  final String title;
  final String content;

  const _LegalSection({
    required this.number,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26.r,
                  height: 26.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    number,
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              content,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
