import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/theme/theme.dart';
import '../common/status_badge.dart';

class WeeklySyllabusCard extends StatelessWidget {
  final SyllabusModel syllabus;
  final bool? isSubmittedOverride;
  final VoidCallback? onTap;

  const WeeklySyllabusCard({
    super.key,
    required this.syllabus,
    this.isSubmittedOverride,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = syllabus.isLocked;

    final bool isCompleted = syllabus.status == SyllabusStatus.completed ||
        (isSubmittedOverride ?? false);

    Widget badge;
    if (isLocked) {
      badge = const StatusBadge(label: 'Terkunci', variant: BadgeVariant.neutral);
    } else if (syllabus.hasAssignment) {
      if (isCompleted) {
        badge = const StatusBadge(label: 'Selesai', variant: BadgeVariant.success);
      } else {
        badge = const StatusBadge(label: 'Tugas Aktif', variant: BadgeVariant.warning);
      }
    } else {
      if (syllabus.status == SyllabusStatus.completed) {
        badge = const StatusBadge(label: 'Selesai', variant: BadgeVariant.success);
      } else {
        badge = const StatusBadge(label: 'Materi Kuliah', variant: BadgeVariant.primary);
      }
    }

    return Opacity(
      opacity: isLocked ? 0.75 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLocked ? null : onTap,
            borderRadius: AppDimensions.roundedMd,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceXl),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              syllabus.weekLabel,
                              style: AppTypography.bodySm,
                            ),
                            badge,
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          syllabus.title,
                          style: AppTypography.labelLg.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          syllabus.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    isLocked ? Icons.lock_outline_rounded : Icons.chevron_right_rounded,
                    color: isLocked ? AppColors.textSecondary : AppColors.textPrimary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
