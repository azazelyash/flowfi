import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/hive_service.dart';
import 'main_navigation_screen.dart';
import 'onboarding_screen.dart';

class AnimatedSplashScreen extends HookWidget {
  const AnimatedSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      Future.delayed(const Duration(milliseconds: 1900), () {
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
            // Clean Logo (No green halo or background circle)
            SizedBox(
              width: 150.w,
              height: 54.h,
              child: SvgPicture.asset(
                AppAssets.flowfiLogo,
                fit: BoxFit.contain,
              ),
            )
                .animate()
                .scale(
                  duration: 650.ms,
                  curve: Curves.easeOutCubic,
                  begin: const Offset(0.92, 0.92),
                  end: const Offset(1.0, 1.0),
                )
                .slideY(
                  duration: 650.ms,
                  curve: Curves.easeOutCubic,
                  begin: 0.05,
                  end: 0,
                )
                .fadeIn(duration: 600.ms),

            SizedBox(height: 14.h),

            // Minimalist Tagline
            Text(
              'Offline-First Cashflow & Expense Tracker',
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.8),
                fontSize: 12.sp,
                letterSpacing: 0.5,
                fontWeight: FontWeight.w400,
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms, delay: 250.ms),
          ],
        ),
      ),
    );
  }
}
