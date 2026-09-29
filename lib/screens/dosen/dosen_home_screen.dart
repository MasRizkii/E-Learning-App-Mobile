import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/app_network_image.dart';
import '../auth/login_screen.dart';
import 'create_course_screen.dart';
import 'dosen_course_detail_screen.dart';

class DosenHomeScreen extends StatefulWidget {
  const DosenHomeScreen({super.key});

  @override
  State<DosenHomeScreen> createState() => _DosenHomeScreenState();
}

class _DosenHomeScreenState extends State<DosenHomeScreen> {
  late List<CourseModel> _dosenCourses;

  @override
  void initState() {
    super.initState();
    // Default courses taught by this lecturer
    _dosenCourses = [
      CourseModel.dummyList[0], // Metode Numerik
      CourseModel.dummyList[1], // Tugas Akhir 1
      const CourseModel(
        id: 'TIK302',
        title: 'Pemodelan & Simulasi Komputer',
        code: 'TIK3020W',
        lecturer: 'Dr. Budi Utomo',
        sks: '3 SKS',
        imageUrl: 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=600&auto=format&fit=crop&q=80',
      ),
    ];
  }

  void _navigateToAddCourse() async {
    final result = await Navigator.of(context).push<CourseModel>(
      MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
    );

    if (result != null) {
      setState(() {
        _dosenCourses.insert(0, result);
      });
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
        title: Text('Keluar dari Akun Dosen', style: AppTypography.h2),
        content: Text('Kembali ke layar login utama?', style: AppTypography.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text('Batal', style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text('Keluar', style: AppTypography.labelMd.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddCourse,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Tambah Mata Kuliah',
          style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.spaceMd),

              // Dosen Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 40),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Dr. Budi Utomo',
                                style: AppTypography.h2.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Text(
                                  'DOSEN CMS',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NIDN: 0412038501 • Fakultas Teknik',
                            style: AppTypography.bodySm.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary, size: 22),
                    tooltip: 'Keluar',
                    onPressed: _showLogoutDialog,
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Lecturer Stat Bento Row
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceMd),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mata Kuliah', style: AppTypography.bodySm.copyWith(fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('${_dosenCourses.length}', style: AppTypography.h1.copyWith(fontSize: 24)),
                          const SizedBox(height: 2),
                          Text('Semester Aktif', style: AppTypography.labelSm.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceMd),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Mahasiswa', style: AppTypography.bodySm.copyWith(fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('148', style: AppTypography.h1.copyWith(fontSize: 24)),
                          const SizedBox(height: 2),
                          Text('Terdaftar di Kelas', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceMd),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tugas Masuk', style: AppTypography.bodySm.copyWith(fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('26', style: AppTypography.h1.copyWith(fontSize: 24, color: AppColors.warningText)),
                          const SizedBox(height: 2),
                          Text('Perlu Diperiksa', style: AppTypography.labelSm.copyWith(color: AppColors.warningText, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Section Title & Add Action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mata Kuliah yang Diampu', style: AppTypography.h2.copyWith(fontSize: 19)),
                      const SizedBox(height: 2),
                      Text('Kelola silabus, unggah materi, dan sesi tugas', style: AppTypography.bodySm),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 26),
                    tooltip: 'Tambah Mata Kuliah',
                    onPressed: _navigateToAddCourse,
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceMd),

              // Courses List
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _dosenCourses.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                itemBuilder: (context, index) {
                  final course = _dosenCourses[index];

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DosenCourseDetailScreen(
                                courseName: course.title,
                                courseCode: course.code,
                                sks: course.sks,
                                imageUrl: course.imageUrl,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                AppNetworkImage(
                                  imageUrl: course.imageUrl,
                                  height: 110,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(160),
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Text(
                                      course.code,
                                      style: AppTypography.labelSm.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(230),
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Text(
                                      course.sks,
                                      style: AppTypography.labelSm.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          course.title,
                                          style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            const Icon(Icons.people_alt_outlined, size: 13, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text('42 Mahasiswa Aktif', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                                            const SizedBox(width: 10),
                                            const Icon(Icons.menu_book_outlined, size: 13, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text('4 Sesi Materi', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySubtle,
                                      borderRadius: AppDimensions.roundedSm,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Kelola',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.primaryDark),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
