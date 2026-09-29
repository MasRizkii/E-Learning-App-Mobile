import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

class BentoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final bool hasBorder;

  const BentoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.spaceLg),
    this.onTap,
    this.backgroundColor = AppColors.surface,
    this.hasBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDimensions.roundedMd,
        border: hasBorder ? Border.all(color: AppColors.border, width: 1.0) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x05111827),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return cardContent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedMd,
        splashColor: AppColors.primarySubtle.withAlpha(128),
        highlightColor: AppColors.surfaceSunken.withAlpha(100),
        child: cardContent,
      ),
    );
  }
}
