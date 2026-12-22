import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../common/app_network_image.dart';
import '../common/status_popup.dart';

class DosenCourseCard extends StatelessWidget {
  final CourseModel course;
  final String semester;
  final String classCode;
  final String assignmentNote;
  final String pendingTag;
  final bool isPendingWarning;
  final Future<void> Function()? onRefresh;

  const DosenCourseCard({
    super.key,
    required this.course,
    required this.semester,
    required this.classCode,
    required this.assignmentNote,
    required this.pendingTag,
    required this.isPendingWarning,
    this.onRefresh,
  });

  Future<void> _openDetail(BuildContext context) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.dosenCourseDetail,
      arguments: {
        'courseName': course.title,
        'courseCode': course.code,
        'sks': course.sks,
        'imageUrl': course.imageUrl,
      },
    );
    await onRefresh?.call();
  }

  void _openSubmissions(BuildContext context) {
    Navigator.of(context).pushNamed(
      AppRoutes.dosenSubmissions,
      arguments: {'courseName': course.title, 'courseCode': course.code},
    );
  }

  Future<void> _addMaterial(BuildContext context) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.createMaterial,
      arguments: {'courseName': course.title, 'courseCode': course.code},
    );
    if (result is! SyllabusModel || !context.mounted) return;
    try {
      await DatabaseService.instance.saveCourseMaterial(
        courseCode: course.code,
        courseTitle: course.title,
        material: result,
      );
      await DatabaseService.instance.refreshMaterialsForCourse(course.code);
      if (!context.mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Materi Tersimpan',
        message: 'Materi "${result.title}" berhasil disimpan!',
        type: AppStatusPopupType.success,
      );
    } catch (e) {
      if (!context.mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Gagal Menyimpan Materi',
        message: 'Gagal menyimpan materi: $e',
        type: AppStatusPopupType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openDetail(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppNetworkImage(
                imageUrl: course.imageUrl,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primarySubtle,
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Text(
                                      course.code,
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '• $semester',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                course.title,
                                style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$classCode • ${course.sks}',
                                style: AppTypography.bodySm.copyWith(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.createMaterial,
                              arguments: {'courseName': course.title, 'courseCode': course.code},
                            ),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: AppDimensions.roundedSm,
                      onTap: () => _openSubmissions(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedSm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.assignment_turned_in_outlined,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      assignmentNote,
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isPendingWarning ? AppColors.warningBg : AppColors.successBg,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Text(
                                pendingTag,
                                style: AppTypography.labelSm.copyWith(
                                  color: isPendingWarning
                                      ? AppColors.warningText
                                      : AppColors.successText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _addMaterial(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primarySubtle,
                              foregroundColor: AppColors.primaryDark,
                              elevation: 0,
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppDimensions.roundedSm,
                              ),
                            ),
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 15,
                              color: AppColors.primaryDark,
                            ),
                            label: Text(
                              '+ Materi',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton.icon(
                          onPressed: () => _openSubmissions(context),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            side: const BorderSide(color: AppColors.primary, width: 1.2),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedSm,
                            ),
                          ),
                          icon: const Icon(
                            Icons.rate_review_outlined,
                            size: 15,
                            color: AppColors.primaryDark,
                          ),
                          label: Text(
                            'Nilai',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton.icon(
                          onPressed: () => _openDetail(context),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            side: const BorderSide(color: AppColors.border, width: 1.2),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedSm,
                            ),
                          ),
                          icon: const Icon(
                            Icons.tune_rounded,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                          label: Text(
                            'Kelola',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
