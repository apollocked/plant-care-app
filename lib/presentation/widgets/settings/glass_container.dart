import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';

/// A quiet grey block that groups related rows. The name is from the old
/// frosted-glass look; in the Countdown style it is flat.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.padding,
    this.margin,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    // A Material, so that taps on rows inside it show.
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: AppColors.fieldTone(Theme.of(context).brightness).bg,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}
