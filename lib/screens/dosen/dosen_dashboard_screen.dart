import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/models/submission_model.dart';
import '../../core/models/user_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/dosen/dosen_course_card.dart';

class DosenDashboardScreen extends StatelessWidget {
  final VoidCallback? onAddCourse;
  final List<CourseModel> courses;
  final VoidCallback? onTapSchedule;
  final VoidCallback? onTapCourses;
  final Future<void> Function()? onRefresh;
  final bool isLoading;

  const DosenDashboardScreen({
    super.key,
    this.onAddCourse,
    this.courses = CourseModel.dummyList,
    this.onTapSchedule,
    this.onTapCourses,
    this.onRefresh,
    this.isLoading = false,
  });

  static const _topBar = AppTopBar(
    title: 'Dasbor Pengajar',
    subtitle: 'Universitas Wahid Hasyim',
    useSafeArea: false,
  );

  @override
  Widget build(BuildContext context) {
    if (isLoading && courses.isEmpty) {
      return Container(
        color: AppColors.surface,
        width: double.infinity,
        height: double.infinity,
        child: const Column(
          children: [
            _topBar,
            Expanded(child: DosenDashboardSkeleton()),
          ],
        ),
      );
    }

    return Container(
      color: AppColors.surface,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _topBar,
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenMargin,
                vertical: AppDimensions.spaceMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Sapaan Personal & Status
                  ValueListenableBuilder<UserModel?>(
                    valueListenable: AuthService.instance.profileNotifier,
                    builder: (context, profile, _) {
                      final lecturerName = (profile?.namaLengkap.trim().isNotEmpty ?? false)
                          ? profile!.namaLengkap.trim()
                          : 'Dr. Budi Utomo';
                      final prodiLabel = (profile?.programStudi.trim().isNotEmpty ?? false)
                          ? 'Dosen ${profile!.programStudi.trim()}'
                          : 'Dosen Teknik Informatika';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang,',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$lecturerName 👋',
                            style: AppTypography.headlineLg.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primarySubtle,
                              borderRadius: AppDimensions.roundedFull,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_rounded, size: 14, color: AppColors.primaryDark),
                                const SizedBox(width: 6),
                                Text(
                                  prodiLabel,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Bento Stat Cards: Dual Metric
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onTapCourses,
                          child: Padding(
                            padding: const EdgeInsets.all(AppDimensions.spaceLg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySubtle,
                                        borderRadius: AppDimensions.roundedSm,
                                      ),
                                      child: const Icon(Icons.class_outlined, size: 18, color: AppColors.primaryDark),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySubtle,
                                        borderRadius: AppDimensions.roundedFull,
                                      ),
                                      child: Text(
                                        'Ganjil 26/27',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primaryDark,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${courses.length}',
                                  style: AppTypography.h1.copyWith(fontSize: 28),
                                ),
                                const SizedBox(height: 2),
                                Text('Kelas Aktif Diampu', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle,
                                  borderRadius: AppDimensions.roundedSm,
                                ),
                                child: const Icon(Icons.groups_outlined, size: 18, color: AppColors.primaryDark),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Text(
                                  'Total',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.primaryDark,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${courses.fold<int>(0, (total, course) => total + course.studentCount)}',
                            style: AppTypography.h1.copyWith(fontSize: 28),
                          ),
                          const SizedBox(height: 2),
                          Text('Mahasiswa Terdaftar', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Quick Info Banner: Jadwal Kuliah Hari Ini (Interactive & Clickable)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (onTapSchedule != null) {
                        onTapSchedule!();
                      } else if (courses.isNotEmpty) {
                        final first = courses.first;
                        Navigator.of(context).pushNamed(
                          AppRoutes.dosenCourseDetail,
                          arguments: {
                            'courseName': first.title,
                            'courseCode': first.code,
                            'sks': first.sks,
                            'imageUrl': first.imageUrl,
                            'studentCount': first.studentCount,
                          },
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySubtle,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.calendar_today_rounded, color: AppColors.primaryDark, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Jadwal Kuliah Hari Ini',
                                        style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySubtle,
                                        borderRadius: AppDimensions.roundedFull,
                                      ),
                                      child: Text(
                                        courses.isNotEmpty ? courses.first.scheduleDay : '-',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primaryDark,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  courses.isNotEmpty
                                      ? '${courses.first.title} • ${courses.first.room}'
                                      : 'Belum ada mata kuliah aktif yang diampu',
                                  style: AppTypography.bodySm.copyWith(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Quick Action Banner: Penilaian Tugas Masuk (Realtime)
              StreamBuilder<List<SubmissionModel>>(
                stream: DatabaseService.instance.submissionsStream,
                initialData: DatabaseService.instance.currentSubmissions,
                builder: (context, snapshot) {
                  final list = snapshot.data ?? [];
                  final pendingCount = list.where((s) => !s.isGraded).length;

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(
                        color: pendingCount > 0 ? AppColors.warning.withAlpha(120) : AppColors.border,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.dosenSubmissions);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: pendingCount > 0 ? AppColors.warningBg : AppColors.primarySubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.assignment_turned_in_rounded,
                                  color: pendingCount > 0 ? AppColors.warningText : AppColors.primaryDark,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Penilaian Tugas Mahasiswa',
                                            style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: pendingCount > 0 ? AppColors.warningBg : AppColors.successBg,
                                            borderRadius: AppDimensions.roundedFull,
                                          ),
                                          child: Text(
                                            '$pendingCount Perlu Dinilai',
                                            style: AppTypography.labelSm.copyWith(
                                              color: pendingCount > 0 ? AppColors.warningText : AppColors.successText,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Periksa dan beri nilai berkas tugas mahasiswa secara realtime.',
                                      style: AppTypography.bodySm.copyWith(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Main Section: Kelas yang Diampu (Tombol tambah dipusatkan di tab Kursus)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Kelas yang Diampu',
                            style: AppTypography.h2.copyWith(fontSize: 17),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            '${courses.length} Kelas',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onAddCourse != null)
                        TextButton.icon(
                          onPressed: onAddCourse,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: const Size(0, 30),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                          label: Text(
                            '+ Buka Kelas',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      if (onTapCourses != null) ...[
                        const SizedBox(width: 4),
                        TextButton.icon(
                          onPressed: onTapCourses,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            minimumSize: const Size(0, 30),
                          ),
                          icon: const Icon(Icons.menu_book_rounded, size: 14, color: AppColors.primary),
                          label: Text(
                            'Lihat Semua',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceMd),

              for (int index = 0; index < courses.length; index++) ...[
                if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                DosenCourseCard(
                  course: courses[index],
                  semester: courses[index].programStudi.isNotEmpty
                      ? courses[index].programStudi
                      : courses[index].sks,
                  classCode: 'Kelas Aktif • ${courses[index].studentCount} Mahasiswa',
                  assignmentNote: 'Silabus Aktif',
                  pendingTag: index == 0 ? 'Perlu Dinilai' : 'Selesai',
                  isPendingWarning: index == 0,
                  onRefresh: onRefresh,
                ),
              ],

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    ],
  ),
);
  }
}
