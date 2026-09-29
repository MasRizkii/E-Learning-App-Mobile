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
        children: [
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
                        'Selamat Datang,',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$studentName 👋',
                        style: AppTypography.h2.copyWith(
                          fontWeight: FontWeight.w700,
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
