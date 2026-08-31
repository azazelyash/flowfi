import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/hive_service.dart';
import '../../services/notification_service.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_toast.dart';
import 'main_navigation_screen.dart';

class OnboardingScreen extends HookWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final currentPage = useState<int>(0);

    final smsGranted = useState<bool>(false);
    final notifGranted = useState<bool>(false);

    useEffect(() {
      Permission.sms.isGranted.then((val) => smsGranted.value = val);
      Permission.notification.isGranted.then((val) => notifGranted.value = val);
      return null;
    }, const []);

    final slides = const [
      _OnboardingSlideData(
        icon: Icons.shield_outlined,
        title: '100% Offline & Private',
        description:
            'Your financial data never leaves your device. No cloud sync required, zero vendor lock-in.',
      ),
      _OnboardingSlideData(
        icon: Icons.mark_email_unread_outlined,
        title: 'Auto-Tracked SMS Drafts',
        description:
            'Automatic on-device bank SMS parser creates draft expenses for quick 1-tap review.',
      ),
      _OnboardingSlideData(
        icon: Icons.insights_rounded,
        title: 'Safe Spend & Analytics',
        description:
            'Real-time daily safe spend math, category budget caps, and multi-month cashflow trends.',
      ),
    ];

    final totalPages = slides.length + 1; // 3 Intro Slides + 1 Permissions Slide

    void finishOnboarding() async {
      final box = Hive.box(HiveService.settingsBoxName);
      await box.put('onboarding_completed', true);
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        );
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            children: [
              // Top Bar / Skip Button
              Align(
                alignment: Alignment.centerRight,
                child: currentPage.value < totalPages - 1
                    ? BouncyPressable(
                        onTap: finishOnboarding,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox(height: 24),
              ),

              SizedBox(height: 12.h),

              // PageView Carousel
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (idx) => currentPage.value = idx,
                  itemCount: totalPages,
                  itemBuilder: (context, idx) {
                    if (idx < slides.length) {
                      final slide = slides[idx];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 110.r,
                            height: 110.r,
                            decoration: BoxDecoration(
                              color: AppColors.accentGreen.withOpacity(0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.accentGreen.withOpacity(0.3),
                                width: 1.5.w,
                              ),
                            ),
                            child: Icon(
                              slide.icon,
                              color: AppColors.accentGreen,
                              size: 52.sp,
                            ),
                          )
                              .animate()
                              .scale(duration: 400.ms, curve: Curves.easeOutBack)
                              .fadeIn(duration: 400.ms),

                          SizedBox(height: 36.h),

                          Text(
                            slide.title,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 12.h),

                          Text(
                            slide.description,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14.sp,
                              height: 1.45,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    }

                    // Permissions Request Slide
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 10.h),
                          Center(
                            child: Container(
                              width: 68.r,
                              height: 68.r,
                              decoration: BoxDecoration(
                                color: AppColors.primaryMint.withOpacity(0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryMint.withOpacity(0.4),
                                  width: 1.w,
                                ),
                              ),
                              child: Icon(
                                Icons.admin_panel_settings_rounded,
                                color: AppColors.primaryMint,
                                size: 32.sp,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Center(
                            child: Text(
                              'App Permissions',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Center(
                            child: Text(
                              'Flowfi works 100% offline. Enable permissions for auto-logging and reminders.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Permission Item 1: SMS Auto-Detection
                          _PermissionCard(
                            icon: Icons.sms_rounded,
                            title: 'SMS Auto-Detection',
                            tag: '100% On-Device',
                            description:
                                'Parses incoming bank debit & credit SMS on your phone to create draft expenses. Zero internet or cloud access.',
                            isGranted: smsGranted.value,
                            onGrantTap: () async {
                              final status = await Permission.sms.request();
                              smsGranted.value = status.isGranted;
                              if (context.mounted) {
                                CustomToast.show(
                                  context,
                                  message: status.isGranted
                                      ? 'SMS permission granted!'
                                      : 'SMS permission denied',
                                  icon: status.isGranted
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                );
                              }
                            },
                          ),

                          SizedBox(height: 12.h),

                          // Permission Item 2: Local Notifications
                          _PermissionCard(
                            icon: Icons.notifications_active_rounded,
                            title: 'Daily Reminders & Alerts',
                            tag: 'Local Alerts',
                            description:
                                'Sends daily 9:00 PM expense logging reminders and instant alerts when a new bank SMS draft is auto-detected.',
                            isGranted: notifGranted.value,
                            onGrantTap: () async {
                              await NotificationService.requestPermissions();
                              await NotificationService.scheduleDailyReminder();
                              final status = await Permission.notification.isGranted;
                              notifGranted.value = status;
                              if (context.mounted) {
                                CustomToast.show(
                                  context,
                                  message: status
                                      ? 'Notifications enabled!'
                                      : 'Notifications denied',
                                  icon: status
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_off_rounded,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Page Dot Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(totalPages, (idx) {
                  final isSelected = currentPage.value == idx;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    width: isSelected ? 24.w : 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryMint
                          : AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  );
                }),
              ),

              SizedBox(height: 24.h),

              // Primary Button
              BouncyPressable(
                onTap: () async {
                  if (currentPage.value < totalPages - 1) {
                    pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    );
                  } else {
                    // Auto request missing permissions on finish if not granted
                    if (!smsGranted.value) {
                      await Permission.sms.request();
                    }
                    if (!notifGranted.value) {
                      await NotificationService.requestPermissions();
                      await NotificationService.scheduleDailyReminder();
                    }
                    finishOnboarding();
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 54.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryMint.withOpacity(0.35),
                        blurRadius: 16.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Text(
                    currentPage.value == totalPages - 1
                        ? 'Get Started with Flowfi'
                        : 'Next',
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String tag;
  final String description;
  final bool isGranted;
  final VoidCallback onGrantTap;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.tag,
    required this.description,
    required this.isGranted,
    required this.onGrantTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isGranted
              ? AppColors.incomeGreen.withOpacity(0.5)
              : AppColors.cardBorder,
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: isGranted
                      ? AppColors.incomeGreen.withOpacity(0.15)
                      : AppColors.accentGreen.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: isGranted ? AppColors.incomeGreen : AppColors.accentGreen,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: AppColors.accentGreen,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              BouncyPressable(
                onTap: onGrantTap,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isGranted
                        ? AppColors.incomeGreen.withOpacity(0.15)
                        : AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGranted
                            ? Icons.check_rounded
                            : Icons.lock_open_rounded,
                        color: isGranted
                            ? AppColors.incomeGreen
                            : AppColors.background,
                        size: 13.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        isGranted ? 'Allowed' : 'Allow',
                        style: TextStyle(
                          color: isGranted
                              ? AppColors.incomeGreen
                              : AppColors.background,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            description,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideData {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingSlideData({
    required this.icon,
    required this.title,
    required this.description,
  });
}
