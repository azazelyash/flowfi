import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/hive_service.dart';
import '../../services/notification_service.dart';
import '../widgets/bouncy_pressable.dart';
import 'main_navigation_screen.dart';

class OnboardingScreen extends HookWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final currentPage = useState<int>(0);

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
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            children: [
              // Top Bar / Skip Button
              Align(
                alignment: Alignment.centerRight,
                child: currentPage.value < slides.length - 1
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

              SizedBox(height: 20.h),

              // PageView Carousel
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (idx) => currentPage.value = idx,
                  itemCount: slides.length,
                  itemBuilder: (context, idx) {
                    final slide = slides[idx];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon circle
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
                  },
                ),
              ),

              // Page Dot Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (idx) {
                  final isSelected = currentPage.value == idx;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    width: isSelected ? 24.w : 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.incomeGreen
                          : AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  );
                }),
              ),

              SizedBox(height: 32.h),

              // Primary Button
              BouncyPressable(
                onTap: () {
                  if (currentPage.value < slides.length - 1) {
                    pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    );
                  } else {
                    NotificationService.requestPermissions();
                    finishOnboarding();
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 54.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.incomeGreen,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.incomeGreen.withOpacity(0.35),
                        blurRadius: 16.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Text(
                    currentPage.value == slides.length - 1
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

              SizedBox(height: 16.h),
            ],
          ),
        ),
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
