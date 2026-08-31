import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../controllers/profile_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/bouncy_pressable.dart';

class AvatarPickerModal extends HookConsumerWidget {
  const AvatarPickerModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AvatarPickerModal(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);

    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 16.h,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            (MediaQuery.of(context).viewPadding.bottom > 0
                ? MediaQuery.of(context).viewPadding.bottom
                : 12.h) +
            28.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          Text(
            'Choose Profile Picture',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Select any of the 24 vector avatars for your account',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
            ),
          ),

          SizedBox(height: 20.h),

          // 4-column Grid of Avatars
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 360.h),
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.0,
              ),
              itemCount: AppAssets.avatars.length,
              itemBuilder: (context, idx) {
                final avatarPath = AppAssets.avatars[idx];
                final isSelected = avatarPath == profile.avatarSvgPath;

                return BouncyPressable(
                  onTap: () {
                    ref
                        .read(profileControllerProvider.notifier)
                        .updateProfile(avatarSvgPath: avatarPath);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentGreen.withOpacity(0.18)
                          : AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accentGreen
                            : AppColors.cardBorder,
                        width: isSelected ? 2.w : 1.w,
                      ),
                    ),
                    child: SvgPicture.asset(
                      avatarPath,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) => Icon(
                        Icons.person_rounded,
                        color: AppColors.textMuted,
                        size: 24.sp,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 300.ms);
  }
}
