import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String badgeText;
  final Color badgeBg;
  final Color badgeFg;
  final String statValue;
  final String statLabel;

  const ProfileStatCard({
    super.key,
    required this.icon,
    this.iconColor = AppColors.primary,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeFg,
    required this.statValue,
    required this.statLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        badgeText,
                        maxLines: 1,
                        style: AppTypography.labelSm.copyWith(
                          color: badgeFg,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            statValue,
            style: AppTypography.h1.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 2),
          Text(
            statLabel,
            style: AppTypography.bodySm.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
