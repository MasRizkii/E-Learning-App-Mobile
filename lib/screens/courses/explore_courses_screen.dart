import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_enrollment_model.dart';
import '../../core/models/course_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_popup.dart';
import '../../widgets/course/course_enroll_bottom_sheet.dart';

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
      body: Column(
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
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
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
                              child: _buildProdiStyleCourseCard(course),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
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

  Widget _buildProdiStyleCourseCard(CourseModel course) {
    final isEnrolled = _isCourseEnrolled(course.courseCode);
    final sksLabel =
        course.sks.isNotEmpty ? course.sks : '${course.sksValue} SKS';
    final hasImage = course.imageUrl.trim().isNotEmpty;
    final hasAvatar =
        course.lecturerAvatarUrl != null &&
        course.lecturerAvatarUrl!.trim().isNotEmpty;

    return GestureDetector(
      onTap: () => isEnrolled
          ? _showAlreadyEnrolledAlert(course)
          : _handleEnroll(course),
      child: Container(
        decoration: BoxDecoration(
          color: isEnrolled ? AppColors.surfaceSunken : AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(
            color: isEnrolled ? AppColors.border : AppColors.border,
          ),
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
            // Banner Gambar Mata Kuliah (Style Prodi)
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
                                  ? [
                                      AppColors.textTertiary,
                                      AppColors.textSecondary,
                                    ]
                                  : [
                                      AppColors.primaryDark,
                                      AppColors.primary,
                                    ],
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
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
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: AppColors.successText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Sudah Diambil',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.successText,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (course.requiresEnrollment)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: AppColors.warningText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Butuh Kunci',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.warningText,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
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
                      _buildTagChip(
                        label: sksLabel,
                        bg: isEnrolled
                            ? AppColors.border
                            : AppColors.primarySubtle,
                        fg: isEnrolled
                            ? AppColors.textSecondary
                            : AppColors.primaryDark,
                      ),
                      if (course.programStudi.trim().isNotEmpty)
                        _buildTagChip(
                          label: course.programStudi,
                          bg: AppColors.background,
                          fg: AppColors.textSecondary,
                          bordered: true,
                        ),
                      _buildTagChip(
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
                      color: isEnrolled
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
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
                                  color: isEnrolled
                                      ? AppColors.border
                                      : AppColors.primarySubtle,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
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
                                style: AppTypography.bodySm.copyWith(
                                  fontSize: 12,
                                ),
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
                                course.room.isNotEmpty
                                    ? course.room
                                    : 'Ruang perkuliahan',
                                style: AppTypography.bodySm.copyWith(
                                  fontSize: 12,
                                ),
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
                    child: ElevatedButton.icon(
                      onPressed: () => isEnrolled
                          ? _showAlreadyEnrolledAlert(course)
                          : _handleEnroll(course),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: isEnrolled
                            ? AppColors.border
                            : AppColors.primary,
                        foregroundColor: isEnrolled
                            ? AppColors.textSecondary
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedSm,
                        ),
                      ),
                      icon: Icon(
                        isEnrolled
                            ? Icons.check_circle_outline_rounded
                            : (course.requiresEnrollment
                                  ? Icons.vpn_key_outlined
                                  : Icons.add_circle_outline_rounded),
                        size: 18,
                      ),
                      label: Text(
                        isEnrolled ? 'Sudah Diambil' : 'Ambil Kursus Ini',
                        style: AppTypography.labelMd.copyWith(
                          color: isEnrolled
                              ? AppColors.textSecondary
                              : Colors.white,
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

  Widget _buildTagChip({
    required String label,
    required Color bg,
    required Color fg,
    bool bordered = false,
  }) {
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
