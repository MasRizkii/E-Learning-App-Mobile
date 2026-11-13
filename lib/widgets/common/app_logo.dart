import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const AppLogo({
    super.key,
    this.size = 40.0,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    final cachePx = (size * MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0))
        .round()
        .clamp(32, 256);

    // Memory-decoded official UNWAHAS logo (works seamlessly in Flutter Web & Mobile without asset loading delay)
    final logoWidget = SizedBox(
      width: size,
      height: size,
      child: Image.memory(
        AppAssets.logoUnwahasBytes,
        width: size,
        height: size,
        cacheWidth: cachePx,
        gaplessPlayback: true,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            AppAssets.logoUnwahasPath,
            width: size,
            height: size,
            cacheWidth: cachePx,
            fit: BoxFit.contain,
          );
        },
      ),
    );

    if (!showText) return logoWidget;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logoWidget,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'E-Learning Kampus',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.15,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Universitas Wahid Hasyim',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
                height: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
