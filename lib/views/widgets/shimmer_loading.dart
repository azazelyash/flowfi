import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.cardBorder,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(borderRadius.r),
        ),
      ),
    );
  }
}

class ShimmerSummaryCard extends StatelessWidget {
  const ShimmerSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 80.w, height: 14.h),
              ShimmerBox(width: 120.w, height: 18.h, borderRadius: 12),
            ],
          ),
          SizedBox(height: 12.h),
          ShimmerBox(width: 160.w, height: 32.h),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ShimmerBox(width: 60.w, height: 12.h),
                    SizedBox(height: 6.h),
                    ShimmerBox(width: 90.w, height: 16.h),
                  ],
                ),
              ),
              Container(width: 1.w, height: 40.h, color: AppColors.cardBorder),
              Expanded(
                child: Column(
                  children: [
                    ShimmerBox(width: 60.w, height: 12.h),
                    SizedBox(height: 6.h),
                    ShimmerBox(width: 90.w, height: 16.h),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
