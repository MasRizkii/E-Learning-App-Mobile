import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../common/app_logo.dart';

class HomeHeader extends StatelessWidget {
  final String studentName;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSearchTap;
  final bool readOnlySearch;

  const HomeHeader({
    super.key,
    this.studentName = 'Arya Pratama',
    this.onSearchChanged,
    this.onNotificationTap,
    this.onSearchTap,
    this.readOnlySearch = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenMargin,
        vertical: AppDimensions.spaceMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Navbar: Brand App Name + Notification Bell
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const AppLogo(size: 38),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'E-Learning Kampus',
                        style: AppTypography.labelLg.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Universitas Wahid Hasyim',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: onNotificationTap,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spaceLg),

          // Greeting Section (Below Navbar)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat Datang,',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$studentName 👋',
                style: AppTypography.h1.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spaceMd),
          TextField(
            onTap: onSearchTap,
            readOnly: readOnlySearch,
            onChanged: onSearchChanged,
            style: AppTypography.bodyMd,
            decoration: InputDecoration(
              hintText: 'Cari kursus, materi, atau tugas...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              suffixIcon: const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              fillColor: AppColors.surface,
              filled: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: const OutlineInputBorder(
                borderRadius: AppDimensions.roundedSm,
                borderSide: BorderSide.none,
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: AppDimensions.roundedSm,
                borderSide: BorderSide.none,
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: AppDimensions.roundedSm,
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
