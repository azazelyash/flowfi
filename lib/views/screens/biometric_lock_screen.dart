import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../controllers/security_controller.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/bouncy_pressable.dart';

class BiometricLockScreen extends HookConsumerWidget {
  final Widget child;

  const BiometricLockScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final securityState = ref.watch(securityControllerProvider);

    useEffect(() {
      if (securityState.isLocked) {
        Future.microtask(() {
          ref.read(securityControllerProvider.notifier).authenticate();
        });
      }
      return null;
    }, [securityState.isLocked]);

    if (!securityState.isLocked) {
      return child;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Lock Icon Shield
              Container(
                width: 90.r,
                height: 90.r,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentGreen.withOpacity(0.3),
                    width: 1.5.w,
                  ),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.accentGreen,
                  size: 42.sp,
                ),
              )
                  .animate()
                  .scale(duration: 400.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms),

              SizedBox(height: 24.h),

              Text(
                'Flowfi Locked',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),

              SizedBox(height: 8.h),

              Text(
                'Authenticate using biometrics or passcode to access your financial tracker',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.sp,
                ),
              ),

              if (securityState.errorMessage.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Text(
                  securityState.errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.expenseRed,
                    fontSize: 12.sp,
                  ),
                ),
              ],

              const Spacer(),

              // Unlock Button
              BouncyPressable(
                onTap: () {
                  ref.read(securityControllerProvider.notifier).authenticate();
                },
                child: Container(
                  width: double.infinity,
                  height: 52.h,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryMint.withOpacity(0.3),
                        blurRadius: 16.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fingerprint_rounded,
                        color: AppColors.background,
                        size: 22.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Unlock with Biometrics',
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
