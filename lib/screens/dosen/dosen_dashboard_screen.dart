import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/app_network_image.dart';

class DosenDashboardScreen extends StatelessWidget {
  final VoidCallback? onAddCourse;
  final List<CourseModel> courses;
  final VoidCallback? onTapSchedule;
  final VoidCallback? onTapCourses;

  const DosenDashboardScreen({
    super.key,
    this.onAddCourse,
    this.courses = CourseModel.dummyList,
    this.onTapSchedule,
    this.onTapCourses,
  });

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          const AppLogo(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dasbor Pengajar',
                  style: AppTypography.h2.copyWith(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Universitas Wahid Hasyim',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _buildHeader(context),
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
                  Text(
                    'Selamat datang,',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
              const SizedBox(height: 2),
              Text(
                'Dr. Budi Utomo 👋',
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
                      'Dosen Teknik Informatika',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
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
                            '128',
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
                      } else {
                        Navigator.of(context).pushNamed(
                          AppRoutes.dosenCourseDetail,
                          arguments: {
                            'courseName': 'Metode Numerik',
                            'courseCode': 'TIK2610W',
                            'sks': '3 SKS',
                            'imageUrl': 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=600&auto=format&fit=crop&q=80',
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
                                        '13.00 WIB',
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
                                  'Metode Numerik • R. Lab Komputasi 3',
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
                  if (onTapCourses != null)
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
              ),

              const SizedBox(height: AppDimensions.spaceMd),

              for (int index = 0; index < courses.length; index++) ...[
                if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                _buildDosenCourseCard(
                  context: context,
                  course: courses[index],
                  semester: 'Semester Ganjil',
                  classCode: 'Kelas A • 42 Mahasiswa',
                  assignmentNote: 'Silabus Aktif',
                  pendingTag: index == 0 ? 'Perlu Dinilai' : 'Selesai',
                  isPendingWarning: index == 0,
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

  Widget _buildDosenCourseCard({
    required BuildContext context,
    required CourseModel course,
    required String semester,
    required String classCode,
    required String assignmentNote,
    required String pendingTag,
    required bool isPendingWarning,
  }) {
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
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.dosenCourseDetail,
              arguments: {
                'courseName': course.title,
                'courseCode': course.code,
                'sks': course.sks,
                'imageUrl': course.imageUrl,
              },
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner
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
                                    decoration: BoxDecoration(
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
                                      style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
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
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.createMaterial,
                                arguments: {
                                  'courseName': course.title,
                                  'courseCode': course.code,
                                },
                              );
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textPrimary),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Task / Submitter Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedSm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.assignment_turned_in_outlined, size: 16, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    assignmentNote,
                                    style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary),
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
                                color: isPendingWarning ? AppColors.warningText : AppColors.successText,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Quick Action CTAs
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.createMaterial,
                                arguments: {
                                  'courseName': course.title,
                                  'courseCode': course.code,
                                },
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primarySubtle,
                              foregroundColor: AppColors.primaryDark,
                              elevation: 0,
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppDimensions.roundedSm,
                              ),
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 15, color: AppColors.primaryDark),
                            label: Text(
                              '+ Tambah Materi',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.dosenCourseDetail,
                              arguments: {
                                'courseName': course.title,
                                'courseCode': course.code,
                                'sks': course.sks,
                                'imageUrl': course.imageUrl,
                              },
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            side: const BorderSide(color: AppColors.border, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedSm,
                            ),
                          ),
                          icon: const Icon(Icons.tune_rounded, size: 15, color: AppColors.textSecondary),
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
