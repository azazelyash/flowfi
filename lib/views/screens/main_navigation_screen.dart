import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../modals/add_transaction_modal.dart';
import '../widgets/bouncy_pressable.dart';
import 'dashboard_screen.dart';

class MainNavigationScreen extends HookWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndexState = useState<int>(0);

    final screens = const [
      DashboardScreen(),
      _PlaceholderScreen(title: 'Analytics'),
      _PlaceholderScreen(title: 'Categories'),
      _PlaceholderScreen(title: 'Settings'),
    ];

    final navItems = const [
      _NavItemData(icon: Icons.dashboard_rounded, label: 'Dashboard'),
      _NavItemData(icon: Icons.bar_chart_rounded, label: 'Analytics'),
      _NavItemData(icon: Icons.grid_view_rounded, label: 'Categories'),
      _NavItemData(icon: Icons.settings_rounded, label: 'Settings'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      // No bottomNavigationBar — use Stack so pill floats with no reserved space
      body: Stack(
        children: [
          // Page content fills the entire screen including behind the pill
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(currentIndexState.value),
              child: screens[currentIndexState.value],
            ),
          ),
          // Floating nav pill — overlays content, no reserved area
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _FloatingNavBar(
              items: navItems,
              currentIndex: currentIndexState.value,
              onItemTapped: (i) => currentIndexState.value = i,
              onFabTapped: () => AddTransactionModal.show(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  final List<_NavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onItemTapped;
  final VoidCallback onFabTapped;

  const _FloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.onItemTapped,
    required this.onFabTapped,
  });

  @override
  Widget build(BuildContext context) {
    // Split items evenly around center FAB
    final leftItems = items.sublist(0, 2);
    final rightItems = items.sublist(2, 4);

    // Pill height used to derive perfect end-cap radius
    const double pillH = 68;
    const double pillRadius = pillH / 2;

    return Container(
      height: (pillH + 28).h,
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Nav Pill
          Positioned(
            bottom: 16.h,
            left: 18.w,
            right: 18.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(pillRadius.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: Container(
                  height: pillH.h,
                  decoration: BoxDecoration(
                    // Low opacity so blurred content beneath bleeds through
                    color: const Color(0xFF0D1828).withOpacity(0.55),
                    borderRadius: BorderRadius.circular(pillRadius.r),
                    border: Border.all(
                      color: const Color(0xFF2A3A55).withOpacity(0.7),
                      width: 1.w,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Left side — icon-only tabs
                      ...leftItems.asMap().entries.map((e) {
                        final i = e.key;
                        final item = e.value;
                        return Expanded(
                          child: _NavTab(
                            icon: item.icon,
                            isSelected: currentIndex == i,
                            onTap: () => onItemTapped(i),
                          ),
                        );
                      }),
                      // Center gap — fixed 68w to match FAB diameter
                      SizedBox(width: 68.w),
                      // Right side — icon-only tabs
                      ...rightItems.asMap().entries.map((e) {
                        final i = e.key + 2;
                        final item = e.value;
                        return Expanded(
                          child: _NavTab(
                            icon: item.icon,
                            isSelected: currentIndex == i,
                            onTap: () => onItemTapped(i),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // FAB — vertically centered within the pill (bottom:16 + pillH/2 - fabR)
          Positioned(
            bottom: 23.h,
            child: _CenterFab(onTap: onFabTapped),
          ),
        ],
      ),
    );
  }
}

class _CenterFab extends StatelessWidget {
  final VoidCallback onTap;

  const _CenterFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      scaleFactor: 0.90,
      child: Container(
        width: 54.r,
        height: 54.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00F5A0), Color(0xFF00C97A)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00F5A0).withOpacity(0.45),
              blurRadius: 18.r,
              spreadRadius: 0,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Icon(
          Icons.add_rounded,
          color: const Color(0xFF0B0F19),
          size: 26.sp,
          weight: 700,
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = AppColors.accentGreen;
    const inactive = Color(0xFF4A5A72);

    return BouncyPressable(
      onTap: onTap,
      scaleFactor: 0.88,
      child: SizedBox(
        height: 68.h,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: isSelected ? active.withOpacity(0.14) : Colors.transparent,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              icon,
              color: isSelected ? active : inactive,
              size: 22.sp,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;

  const _NavItemData({required this.icon, required this.label});
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;

  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction_rounded,
                color: AppColors.textSecondary, size: 48.sp),
            SizedBox(height: 16.h),
            Text(
              title,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Coming soon in the next phase',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }
}
