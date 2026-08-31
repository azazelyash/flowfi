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
    final downOffset = useState<Offset?>(null);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        // Record touch down position
        downOffset.value = event.position;
        isPressed.value = true;
        if (enableHaptics) HapticFeedback.lightImpact();
      },
      onPointerUp: (event) {
        final startPos = downOffset.value;
        isPressed.value = false;

        // Calculate drag distance to cancel tap if scrolling/dragging
        if (startPos != null && onTap != null) {
          final distance = (event.position - startPos).distance;
          if (distance < 10.0) {
            onTap!();
          }
        }
        downOffset.value = null;
      },
      onPointerCancel: (_) {
        isPressed.value = false;
        downOffset.value = null;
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
