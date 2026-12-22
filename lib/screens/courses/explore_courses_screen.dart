import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_enrollment_model.dart';
import '../../core/models/course_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_popup.dart';
import '../../widgets/course/course_enroll_bottom_sheet.dart';
import '../../widgets/course/explore_course_card.dart';

/// Katalog eksplorasi mata kuliah UNWAHAS (menggabungkan pencarian + filter prodi
/// dengan tampilan card bergaya katalog program studi).
class ExploreCoursesScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final String? initialProdi;

  const ExploreCoursesScreen({
    super.key,
    this.onBackToHome,
    this.initialProdi,
  });

  @override
  State<ExploreCoursesScreen> createState() => _ExploreCoursesScreenState();
}

class _ExploreCoursesScreenState extends State<ExploreCoursesScreen> {
  static const List<String> _prodiFilters = [
    'Semua',
    'Teknik Informatika',
    'Teknik Mesin',
    'Farmasi',
    'Manajemen',
    'Ilmu Hukum',
  ];

  static const Map<String, List<String>> _prodiAliases = {
    'Teknik Informatika': ['informatika', 'tik'],
    'Teknik Mesin': ['mesin', 'tsm'],
    'Farmasi': ['farmasi', 'frm'],
    'Manajemen': ['manajemen', 'mnj'],
    'Ilmu Hukum': ['hukum', 'hkm'],
  };

  final _searchController = TextEditingController();
  String _searchQuery = '';
  late String _selectedProdi;

  List<CourseModel> _courses = const [];
  Set<String> _enrolledCodes = const {};
  bool _isLoading = false;
  StreamSubscription<List<CourseEnrollmentModel>>? _enrollmentsSub;
  RealtimeChannel? _coursesChannel;

  @override
  void initState() {
    super.initState();
    _selectedProdi = _resolveInitialProdi(widget.initialProdi);

    // Seed offline catalog synchronously so offline UI/widget tests render immediately.
    if (SupabaseConfig.client == null) {
      _courses = CourseModel.dummyList;
    }

    _enrollmentsSub = DatabaseService.instance.enrollmentsStream.listen((list) {
      if (!mounted) return;
      setState(() {
        _enrolledCodes = list.map((e) => e.courseCode.trim().toUpperCase()).toSet();
      });
    });

    _subscribeRealtimeCourses();
    _loadData();
  }

  String _resolveInitialProdi(String? raw) {
    final clean = raw?.trim() ?? '';
    if (clean.isEmpty) return 'Semua';
    final lower = clean.toLowerCase();
    for (final option in _prodiFilters) {
      if (option == 'Semua') continue;
      if (option.toLowerCase() == lower || lower.contains(option.toLowerCase())) {
        return option;
      }
      final aliases = _prodiAliases[option] ?? const [];
      if (aliases.any((alias) => lower.contains(alias))) {
        return option;
      }
    }
    return 'Semua';
  }

  void _subscribeRealtimeCourses() {
    final client = SupabaseConfig.client;
    if (client == null) return;
    final channel = client.channel('explore-courses-live');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'courses',
          callback: (_) {
            if (mounted) {
              _loadData(silent: true);
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'profiles',
          callback: (_) {
            if (mounted) {
              _loadData(silent: true);
            }
          },
        )
        .subscribe();
    _coursesChannel = channel;
  }

  @override
  void dispose() {
    _enrollmentsSub?.cancel();
    final channel = _coursesChannel;
    if (channel != null) {
      SupabaseConfig.client?.removeChannel(channel);
    }
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent && mounted && _courses.isEmpty) {
      setState(() => _isLoading = true);
    }

    try {
      final results = await Future.wait([
        DatabaseService.instance.fetchCourses(),
        DatabaseService.instance.fetchMyEnrollments(),
      ]);
      final courses = results[0] as List<CourseModel>;
      final enrollments = results[1] as List<CourseEnrollmentModel>;
      if (!mounted) return;
      setState(() {
        _courses = courses;
        _enrolledCodes = enrollments
            .map((e) => e.courseCode.trim().toUpperCase())
            .toSet();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (_courses.isEmpty && SupabaseConfig.client == null) {
          _courses = CourseModel.dummyList;
        }
        _isLoading = false;
      });
    }
  }

  bool _isCourseEnrolled(String courseCode) {
    final clean = courseCode.trim().toUpperCase();
    return _enrolledCodes.contains(clean) ||
        DatabaseService.instance.isEnrolledInCourse(clean);
  }

  bool _matchesSelectedProdi(CourseModel course) {
    if (_selectedProdi == 'Semua') return true;
    final selectedLower = _selectedProdi.toLowerCase();
    final prodiLower = course.programStudi.toLowerCase();
    final codeLower = course.courseCode.toLowerCase();

    if (prodiLower.contains(selectedLower)) return true;

    final aliases = _prodiAliases[_selectedProdi] ?? const [];
    for (final alias in aliases) {
      if (prodiLower.contains(alias) || codeLower.startsWith(alias)) {
        return true;
      }
    }
    return false;
  }

  List<CourseModel> get _filteredCourses {
    final query = _searchQuery.trim().toLowerCase();
    return _courses.where((course) {
      if (!_matchesSelectedProdi(course)) return false;
      if (query.isEmpty) return true;
      return course.name.toLowerCase().contains(query) ||
          course.courseCode.toLowerCase().contains(query) ||
          course.lecturer.toLowerCase().contains(query) ||
          course.programStudi.toLowerCase().contains(query) ||
          course.room.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _showAlreadyEnrolledAlert(CourseModel course) async {
    await showAppStatusPopup(
      context: context,
      title: 'Kursus Sudah Diambil',
      message:
          'Kursus "${course.name}" (${course.courseCode}) sudah Anda ambil dan tidak dapat diambil ulang.',
      type: AppStatusPopupType.info,
    );
  }

  Future<void> _handleEnroll(CourseModel course) async {
    if (_isCourseEnrolled(course.courseCode)) {
      await _showAlreadyEnrolledAlert(course);
      return;
    }

    final enrolled = await showCourseEnrollBottomSheet(
      context: context,
      courseCode: course.courseCode,
      courseTitle: course.name,
      lecturerName: course.lecturer,
      sksLabel: course.sks.isNotEmpty ? course.sks : '${course.sksValue} SKS',
      requiresKey: course.requiresEnrollment,
      isProdiVariant: true,
    );

    if (!mounted || !enrolled) return;

    await _loadData(silent: true);
    if (!mounted) return;

    await showAppStatusPopup(
      context: context,
      title: 'Berhasil Mendaftar Kursus',
      message:
          'Selamat! Anda resmi terdaftar pada mata kuliah "${course.name}" (${course.courseCode}).',
      type: AppStatusPopupType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCourses;
    final canPop = Navigator.of(context).canPop();
    final hasBack = widget.onBackToHome != null || canPop;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        title: 'Eksplorasi Kursus',
        subtitle: 'Katalog Mata Kuliah UNWAHAS',
        showBack: hasBack,
        backTooltip:
            widget.onBackToHome != null ? 'Kembali ke Beranda' : 'Kembali',
        onBack: hasBack
            ? (widget.onBackToHome ?? () => Navigator.of(context).maybePop())
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: AppTypography.bodyMd.copyWith(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Cari mata kuliah, kode, prodi, atau dosen...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                              size: 18,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedFull,
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedFull,
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedFull,
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _prodiFilters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final prodi = _prodiFilters[index];
                      final isSelected = _selectedProdi == prodi;
                      return ChoiceChip(
                        label: Text(prodi),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _selectedProdi = prodi),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        labelStyle: AppTypography.labelMd.copyWith(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedFull,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: _isLoading && _courses.isEmpty
                  ? const CourseListSkeleton()
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Katalog Mata Kuliah',
                                    style: AppTypography.h2.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _selectedProdi == 'Semua'
                                        ? '${filtered.length} mata kuliah tersedia'
                                        : '$_selectedProdi • ${filtered.length} mata kuliah',
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Text(
                                'Ganjil 2026/2027',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (filtered.isEmpty)
                          _buildEmptyState()
                        else
                          ...filtered.map(
                            (course) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ExploreCourseCard(
                                course: course,
                                isEnrolled: _isCourseEnrolled(course.courseCode),
                                onTap: () => _isCourseEnrolled(course.courseCode)
                                    ? _showAlreadyEnrolledAlert(course)
                                    : _handleEnroll(course),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              size: 32,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Mata kuliah tidak ditemukan',
            style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Coba ubah kata kunci pencarian atau pilih filter program studi lainnya.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
