import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';

class AppUpdateScreen extends HookWidget {
  final String? appStoreUrl;
  final String currentVersion;
  final String newVersion;
  final String? releaseNotes;

  const AppUpdateScreen({
    super.key,
    this.appStoreUrl,
    this.currentVersion = '1.0.0',
    this.newVersion = '1.1.0',
    this.releaseNotes,
  });

  Future<void> _launchStore(BuildContext context) async {
    final String defaultUrl = Platform.isIOS
        ? 'https://apps.apple.com/app/id6400000000'
        : 'https://play.google.com/store/apps/details?id=com.azazelyash.flowfi';

    final Uri targetUri = Uri.parse(
      (appStoreUrl != null && appStoreUrl!.isNotEmpty)
          ? appStoreUrl!
          : defaultUrl,
    );

    try {
      if (await canLaunchUrl(targetUri)) {
        await launchUrl(targetUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(targetUri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      // Fallback open browser if standard launch fails
      await launchUrl(targetUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLaunching = useState(false);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Column(
              children: [
                SizedBox(height: 20.h),

                // Top Brand Logo
                SizedBox(
                  width: 120.w,
                  height: 44.h,
                  child: SvgPicture.asset(
                    AppAssets.flowfiLogo,
                    fit: BoxFit.contain,
                  ),
                ).animate().fadeIn(duration: 500.ms),

                const Spacer(),

                // Animated Glowing Update Icon
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background Glow Pulse
                    Container(
                      width: 130.r,
                      height: 130.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryMint.withValues(alpha: 0.15),
                      ),
                    )
                        .animate(
                          onPlay: (controller) => controller.repeat(reverse: true),
                        )
                        .scale(
                          duration: 1500.ms,
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.15, 1.15),
                          curve: Curves.easeInOut,
                        )
                        .fade(
                          duration: 1500.ms,
                          begin: 0.4,
                          end: 0.8,
                        ),

                    // Icon Container
                    Container(
                      width: 96.r,
                      height: 96.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF1E293B),
                            Color(0xFF0F172A),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: AppColors.primaryMint.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryMint.withValues(alpha: 0.25),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.system_update_rounded,
                          size: 44.r,
                          color: AppColors.primaryMint,
                        ),
                      ),
                    )
                        .animate()
                        .scale(
                          duration: 700.ms,
                          curve: Curves.elasticOut,
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1.0, 1.0),
                        )
                        .slideY(
                          duration: 700.ms,
                          begin: -0.2,
                          end: 0,
                        ),
                  ],
                ),

                SizedBox(height: 32.h),

                // Main Title
                Text(
                  'Time to Update!',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 200.ms),

                SizedBox(height: 10.h),

                // Version Badge Chips
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _VersionBadge(
                      label: 'Current: v$currentVersion',
                      isHighlight: false,
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14.r,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 8.w),
                    _VersionBadge(
                      label: 'New: v$newVersion',
                      isHighlight: true,
                    ),
                  ],
                ).animate().fadeIn(duration: 500.ms, delay: 300.ms),

                SizedBox(height: 24.h),

                // Release Notes / Update Details Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(18.w),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.cardBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 18.r,
                            color: AppColors.accentGreen,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "What's New in Flowfi",
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        (releaseNotes != null && releaseNotes!.trim().isNotEmpty)
                            ? releaseNotes!
                            : '• Performance enhancements & smoother analytics.\n'
                                '• Critical stability and bug fixes.\n'
                                '• Refined offline-first data sync experience.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.sp,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideY(
                      duration: 600.ms,
                      begin: 0.1,
                      end: 0,
                      curve: Curves.easeOutCubic,
                    ),

                const Spacer(),

                // Subtitle Note
                Text(
                  'Please update to the latest version to continue using Flowfi smoothly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 500.ms),

                SizedBox(height: 16.h),

                // Primary Mandatory CTA Button
                SizedBox(
                  width: double.infinity,
                  height: 54.h,
                  child: ElevatedButton(
                    onPressed: isLaunching.value
                        ? null
                        : () async {
                            isLaunching.value = true;
                            await _launchStore(context);
                            isLaunching.value = false;
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMint,
                      foregroundColor: Colors.black,
                      elevation: 4,
                      shadowColor: AppColors.primaryMint.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isLaunching.value)
                          SizedBox(
                            width: 20.r,
                            height: 20.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                            ),
                          )
                        else ...[
                          Text(
                            'Update App Now',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.download_rounded,
                            size: 20.r,
                          ),
                        ],
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms, delay: 600.ms).scale(
                      duration: 400.ms,
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1.0, 1.0),
                    ),

                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VersionBadge extends StatelessWidget {
  final String label;
  final bool isHighlight;

  const _VersionBadge({
    required this.label,
    required this.isHighlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppColors.primaryMint.withValues(alpha: 0.15)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isHighlight
              ? AppColors.primaryMint.withValues(alpha: 0.4)
              : AppColors.cardBorder,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isHighlight ? AppColors.primaryMint : AppColors.textSecondary,
          fontSize: 11.sp,
          fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
