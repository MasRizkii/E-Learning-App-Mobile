import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../common/app_network_image.dart';

class ExploreCourseCard extends StatelessWidget {
  final CourseModel course;
  final bool isEnrolled;
  final VoidCallback onTap;

  const ExploreCourseCard({
    super.key,
    required this.course,
    required this.isEnrolled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sksLabel = course.sks.isNotEmpty ? course.sks : '${course.sksValue} SKS';
    final hasImage = course.imageUrl.trim().isNotEmpty;
    final hasAvatar = course.lecturerAvatarUrl != null &&
        course.lecturerAvatarUrl!.trim().isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isEnrolled ? AppColors.surfaceSunken : AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x05111827),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 132,
                  width: double.infinity,
                  child: hasImage
                      ? ColorFiltered(
                          colorFilter: isEnrolled
                              ? const ColorFilter.matrix(<double>[
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0, 0, 0, 1, 0,
                                ])
                              : const ColorFilter.mode(
                                  Colors.transparent,
                                  BlendMode.multiply,
                                ),
                          child: AppNetworkImage(
                            imageUrl: course.imageUrl,
                            width: double.infinity,
                            height: 132,
                            fit: BoxFit.cover,
                            placeholderIcon: Icons.school_outlined,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isEnrolled
                                  ? [AppColors.textTertiary, AppColors.textSecondary]
                                  : [AppColors.primaryDark, AppColors.primary],
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 42,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(75),
                          Colors.transparent,
                          Colors.black.withAlpha(isEnrolled ? 150 : 120),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(165),
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Text(
                      course.courseCode,
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                if (isEnrolled)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _BannerStatusPill(
                      icon: Icons.check_circle_rounded,
                      label: 'Sudah Diambil',
                      bg: AppColors.successBg,
                      fg: AppColors.successText,
                    ),
                  )
                else if (course.requiresEnrollment)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _BannerStatusPill(
                      icon: Icons.lock_outline_rounded,
                      label: 'Butuh Kunci',
                      bg: AppColors.warningBg,
                      fg: AppColors.warningText,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _TagChip(
                        label: sksLabel,
                        bg: isEnrolled ? AppColors.border : AppColors.primarySubtle,
                        fg: isEnrolled ? AppColors.textSecondary : AppColors.primaryDark,
                      ),
                      if (course.programStudi.trim().isNotEmpty)
                        _TagChip(
                          label: course.programStudi,
                          bg: AppColors.background,
                          fg: AppColors.textSecondary,
                          bordered: true,
                        ),
                      _TagChip(
                        label: 'Semester ${course.semester}',
                        bg: AppColors.background,
                        fg: AppColors.textSecondary,
                        bordered: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    course.name,
                    style: AppTypography.h2.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isEnrolled ? AppColors.textSecondary : AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: hasAvatar
                              ? AppNetworkImage(
                                  imageUrl: course.lecturerAvatarUrl!.trim(),
                                  width: 26,
                                  height: 26,
                                  fit: BoxFit.cover,
                                  placeholderIcon: Icons.person_outline_rounded,
                                )
                              : Container(
                                  color: isEnrolled ? AppColors.border : AppColors.primarySubtle,
                                  alignment: Alignment.center,
                                  child: Text(
                                    course.lecturerInitials,
                                    style: AppTypography.labelSm.copyWith(
                                      color: isEnrolled
                                          ? AppColors.textSecondary
                                          : AppColors.primaryDark,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          course.lecturer,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppDimensions.roundedSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                course.scheduleTime.isNotEmpty
                                    ? course.scheduleTime
                                    : 'Jadwal menyusul',
                                style: AppTypography.bodySm.copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.meeting_room_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                course.room.isNotEmpty ? course.room : 'Ruang perkuliahan',
                                style: AppTypography.bodySm.copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.groups_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${course.studentCount}/${course.capacity} Mhs',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: isEnrolled ? AppColors.border : AppColors.primary,
                        foregroundColor: isEnrolled ? AppColors.textSecondary : Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedSm,
                        ),
                      ),
                      child: Text(
                        isEnrolled ? 'Sudah Diambil' : 'Ambil Kursus',
                        style: AppTypography.labelMd.copyWith(
                          color: isEnrolled ? AppColors.textSecondary : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerStatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _BannerStatusPill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final bool bordered;

  const _TagChip({
    required this.label,
    required this.bg,
    required this.fg,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppDimensions.roundedFull,
        border: bordered ? Border.all(color: AppColors.border) : null,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}
