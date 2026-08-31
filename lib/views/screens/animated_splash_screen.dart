import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/hive_service.dart';
import 'main_navigation_screen.dart';
import 'onboarding_screen.dart';

class AnimatedSplashScreen extends HookWidget {
  const AnimatedSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (!context.mounted) return;
        final box = Hive.box(HiveService.settingsBoxName);
        final completed =
            box.get('onboarding_completed', defaultValue: false) as bool;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (_, anim, __) => FadeTransition(
              opacity: anim,
              child: completed
                  ? const MainNavigationScreen()
                  : const OnboardingScreen(),
            ),
          ),
        );
      });
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glowing Logo Badge
            Container(
              width: 90.r,
              height: 90.r,
              decoration: BoxDecoration(
                color: AppColors.incomeGreen.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.incomeGreen.withOpacity(0.4),
                  width: 1.5.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.incomeGreen.withOpacity(0.3),
                    blurRadius: 24.r,
                    spreadRadius: 2.r,
                  ),
                ],
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.incomeGreen,
                size: 46.sp,
              ),
            )
                .animate()
                .scale(
                  duration: 600.ms,
                  curve: Curves.easeOutBack,
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                )
                .fadeIn(duration: 500.ms),

            SizedBox(height: 24.h),

            // Flowfi Brand Title
            Text(
              'Flowfi',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 32.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
              ),
            )
                .animate()
                .slideY(
                  begin: 0.2,
                  end: 0,
                  duration: 500.ms,
                  curve: Curves.easeOutCubic,
                )
                .fadeIn(duration: 500.ms, delay: 150.ms),

            SizedBox(height: 6.h),

            // Tagline
            Text(
              'Offline-First Cashflow & Expense Tracker',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                letterSpacing: 0.4,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms, delay: 300.ms),
          ],
        ),
      ),
    );
  }
}
