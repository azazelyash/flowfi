import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_colors.dart';

class QuickAddFab extends StatelessWidget {
  final VoidCallback onPressed;

  const QuickAddFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.incomeGreen.withOpacity(0.4),
            blurRadius: 15.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: onPressed,
        backgroundColor: AppColors.incomeGreen,
        elevation: 0,
        shape: const CircleBorder(),
        child: Icon(
          Icons.add_rounded,
          color: AppColors.background,
          size: 28.sp,
        ),
      ),
    );
  }
}
