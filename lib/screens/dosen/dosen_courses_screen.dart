import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_popup.dart';

class DosenCoursesScreen extends StatefulWidget {
  final List<CourseModel> courses;
  final VoidCallback? onAddCourse;
  final ValueChanged<CourseModel>? onCourseAdded;
  final Future<void> Function()? onRefresh;
  final bool isLoading;

  const DosenCoursesScreen({
    super.key,
    this.courses = const [],
    this.onAddCourse,
    this.onCourseAdded,
    this.onRefresh,
    this.isLoading = false,
  });

  @override
  State<DosenCoursesScreen> createState() => _DosenCoursesScreenState();
}

class _DosenCoursesScreenState extends State<DosenCoursesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseModel> get _activeCourses => widget.courses;

  List<CourseModel> get _filteredCourses {
    final list = _activeCourses;
    if (_searchQuery.trim().isEmpty) return list;
    final query = _searchQuery.toLowerCase();
    return list.where((c) {
      return c.title.toLowerCase().contains(query) ||
          c.code.toLowerCase().contains(query) ||
          c.lecturer.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _addMaterial(CourseModel course) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.createMaterial,
      arguments: {'courseName': course.title, 'courseCode': course.code},
    );
    if (result is! SyllabusModel || !mounted) return;
    try {
      await DatabaseService.instance.saveCourseMaterial(
        courseCode: course.code,
        courseTitle: course.title,
        material: result,
      );
      await DatabaseService.instance.refreshMaterialsForCourse(course.code);
      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Materi Tersimpan',
        message: 'Materi "${result.title}" berhasil disimpan.',
        type: AppStatusPopupType.success,
      );
    } catch (error) {
      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Gagal Menyimpan Materi',
        message: 'Materi gagal disimpan: $error',
        type: AppStatusPopupType.error,
      );
    }
  }

  Future<void> _handleCreateCourse() async {
    final result = await Navigator.of(context).pushNamed(AppRoutes.createCourse);
    if (result is CourseModel && mounted) {
      widget.onCourseAdded?.call(result);
    }
  }

  static const _topBar = AppTopBar(
    title: 'Mata Kuliah Diampu',
    subtitle: 'Universitas Wahid Hasyim',
    useSafeArea: false,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.courses.isEmpty) {
      return const Material(
        color: AppColors.surface,
        child: SizedBox.expand(
          child: Column(
            children: [
              _topBar,
              Expanded(child: CourseListSkeleton()),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredCourses;

    return Material(
      color: AppColors.surface,
      child: SizedBox.expand(
        child: Column(
        children: [
          _topBar,
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.onRefresh ?? () async {},
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenMargin,
                  vertical: AppDimensions.spaceMd,
                ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Field
                  TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Cari mata kuliah atau kode...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel_rounded, size: 18, color: AppColors.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  fillColor: AppColors.background,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: const OutlineInputBorder(
                    borderRadius: AppDimensions.roundedMd,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // BIG PROMINENT "TAMBAH MATA KULIAH BARU" BUTTON
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF56C596), Color(0xFF2E8B57)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppDimensions.roundedLg,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3556C596),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: AppDimensions.roundedLg,
                    onTap: _handleCreateCourse,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(230),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              size: 32,
                              color: Color(0xFF2E8B57),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tambah Mata Kuliah Baru',
                                  style: AppTypography.h2.copyWith(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Buka kelas baru, kelola silabus & mahasiswa',
                                  style: AppTypography.bodySm.copyWith(
                                    color: Colors.white.withAlpha(230),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Section Header: Daftar Kelas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Semua Kelas Diampu',
                        style: AppTypography.h2.copyWith(fontSize: 18),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          '${filtered.length} Kelas',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: _handleCreateCourse,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 32),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                    label: Text(
                      'Buka Kelas',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceMd),

              if (filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.school_outlined, size: 48, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text('Tidak ada mata kuliah', style: AppTypography.h2.copyWith(fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Tekan tombol di bawah untuk menambahkan kelas baru.', style: AppTypography.bodySm),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _handleCreateCourse,
                        icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                        label: const Text('Tambah Mata Kuliah Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(0, 40),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (int index = 0; index < filtered.length; index++) ...[
                  if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                  _buildCourseCard(context, filtered[index]),
                ],

              const SizedBox(height: 100),
            ],
          ),
        ),
            ),
      ),
        ],
      ),
    ),
  );
}

  Widget _buildCourseCard(BuildContext context, CourseModel course) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await Navigator.of(context).pushNamed(
              AppRoutes.dosenCourseDetail,
              arguments: {
                'courseName': course.title,
                'courseCode': course.code,
                'sks': course.sks,
                'imageUrl': course.imageUrl,
                'studentCount': course.studentCount,
              },
            );
            await widget.onRefresh?.call();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Banner Image
              AppNetworkImage(
                imageUrl: course.imageUrl,
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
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
                        Text(
                          course.sks,
                          style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          '• ${course.programStudi}',
                          style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      course.title,
                      style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people_outline_rounded, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text('${course.studentCount} Mahasiswa', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(course.scheduleTime, style: AppTypography.bodySm.copyWith(fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _addMaterial(course),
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
                          onPressed: () async {
                            await Navigator.of(context).pushNamed(
                              AppRoutes.dosenCourseDetail,
                              arguments: {
                                'courseName': course.title,
                                'courseCode': course.code,
                                'sks': course.sks,
                                'imageUrl': course.imageUrl,
                                'studentCount': course.studentCount,
                              },
                            );
                            await widget.onRefresh?.call();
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
                            'Kelola Silabus',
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
