import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_colors.dart';

class CustomPullToRefresh extends HookWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const CustomPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final pullOffset = useState<double>(0.0);
    final isRefreshing = useState<bool>(false);

    Future<void> triggerRefresh() async {
      isRefreshing.value = true;
      pullOffset.value = 55.h;
      try {
        await onRefresh();
      } finally {
        if (context.mounted) {
          isRefreshing.value = false;
          pullOffset.value = 0.0;
        }
      }
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (isRefreshing.value) return false;

        final pixels = notification.metrics.pixels;

        if (notification is ScrollUpdateNotification || notification is OverscrollNotification) {
          if (pixels < 0) {
            pullOffset.value = (-pixels).clamp(0.0, 90.h);
          } else if (notification is OverscrollNotification && notification.overscroll < 0) {
            final delta = notification.overscroll.abs() * 0.5;
            pullOffset.value = (pullOffset.value + delta).clamp(0.0, 90.h);
          } else if (pixels >= 0 && !isRefreshing.value) {
            pullOffset.value = 0.0;
          }
        }

        if (notification is ScrollEndNotification) {
          if (pullOffset.value >= 40.h && !isRefreshing.value) {
            triggerRefresh();
          } else if (!isRefreshing.value) {
            pullOffset.value = 0.0;
          }
        }
        return false;
      },
      child: Stack(
        children: [
          // Content translated down when pulling
          AnimatedContainer(
            duration: isRefreshing.value
                ? const Duration(milliseconds: 250)
                : const Duration(milliseconds: 60),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, isRefreshing.value ? 55.h : 0, 0),
            child: child,
          ),

          // Top Floating Indicator Pill
          if (pullOffset.value > 4.h || isRefreshing.value)
            Positioned(
              top: (pullOffset.value * 0.35).clamp(8.h, 32.h),
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.accentGreen.withOpacity(0.4),
                      width: 1.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGreen.withOpacity(0.2),
                        blurRadius: 16.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isRefreshing.value)
                        SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.w,
                            color: AppColors.accentGreen,
                          ),
                        )
                      else
                        Transform.rotate(
                          angle: (pullOffset.value / 40.h) * 3.14159 * 2,
                          child: Icon(
                            Icons.sync_rounded,
                            color: AppColors.accentGreen,
                            size: 18.sp,
                          ),
                        ),
                      SizedBox(width: 8.w),
                      Text(
                        isRefreshing.value
                            ? 'Syncing Transactions...'
                            : (pullOffset.value >= 40.h
                                ? 'Release to Refresh'
                                : 'Pull to Sync'),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 150.ms)
                    .scale(begin: const Offset(0.85, 0.85), end: const Offset(1.0, 1.0)),
              ),
            ),
        ],
      ),
    );
  }
}
