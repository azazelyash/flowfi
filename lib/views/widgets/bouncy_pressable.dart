import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BouncyPressable extends HookWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleFactor;
  final bool enableHaptics;

  const BouncyPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scaleFactor = 0.94,
    this.enableHaptics = true,
  });

  @override
  Widget build(BuildContext context) {
    final isPressed = useState<bool>(false);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        // Fires immediately on physical touch — no gesture disambiguation delay
        isPressed.value = true;
        if (enableHaptics) HapticFeedback.lightImpact();
      },
      onPointerUp: (_) {
        isPressed.value = false;
        if (onTap != null) onTap!();
      },
      onPointerCancel: (_) {
        isPressed.value = false;
      },
      child: AnimatedScale(
        scale: isPressed.value ? scaleFactor : 1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        child: child,
      ),
    );
  }
}
