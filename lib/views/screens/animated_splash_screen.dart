import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:upgrader/upgrader.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/hive_service.dart';
import 'app_update_screen.dart';
import 'main_navigation_screen.dart';
import 'onboarding_screen.dart';

class AnimatedSplashScreen extends HookWidget {
  const AnimatedSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final upgrader = useMemoized(
      () => Upgrader(
        durationUntilAlertAgain: Duration.zero,
      ),
    );

    useEffect(() {
      Future.microtask(() async {
        await upgrader.initialize();
        if (!context.mounted) return;

        if (upgrader.blocked() || upgrader.isUpdateAvailable()) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (context, anim, secondaryAnim) => FadeTransition(
                opacity: anim,
                child: AppUpdateScreen(
                  appStoreUrl: upgrader.currentAppStoreListingURL,
                  currentVersion: upgrader.currentInstalledVersion ?? '1.0.0',
                  newVersion: upgrader.currentAppStoreVersion ?? '1.1.0',
                  releaseNotes: upgrader.releaseNotes,
                ),
              ),
            ),
          );
          return;
        }

        // Delay splash animation duration before navigating
        await Future.delayed(const Duration(milliseconds: 1900));
        if (!context.mounted) return;

        if (upgrader.blocked() || upgrader.isUpdateAvailable()) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (context, anim, secondaryAnim) => FadeTransition(
                opacity: anim,
                child: AppUpdateScreen(
                  appStoreUrl: upgrader.currentAppStoreListingURL,
                  currentVersion: upgrader.currentInstalledVersion ?? '1.0.0',
                  newVersion: upgrader.currentAppStoreVersion ?? '1.1.0',
                  releaseNotes: upgrader.releaseNotes,
                ),
              ),
            ),
          );
          return;
        }

        final box = Hive.box(HiveService.settingsBoxName);
        final completed =
            box.get('onboarding_completed', defaultValue: false) as bool;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (context, anim, secondaryAnim) => FadeTransition(
              opacity: anim,
              child: completed
                  ? const MainNavigationScreen()
                  : const OnboardingScreen(),
            ),
          ),
        );
      });
      return null;
    }, [upgrader]);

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
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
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
