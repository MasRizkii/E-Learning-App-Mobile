import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_model.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/course/weekly_syllabus_card.dart';
import '../materials/material_detail_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String lecturerName;
  final String? lecturerAvatarUrl;
  final String? imageUrl;
  final String? description;
  final List<SyllabusModel> syllabi;

  const CourseDetailScreen({
    super.key,
    this.courseName = 'Metode Numerik',
    this.courseCode = 'TIK2610W',
    this.lecturerName = 'Dr. Budi Utomo',
    this.lecturerAvatarUrl,
    this.imageUrl,
    this.description,
    this.syllabi = SyllabusModel.dummySyllabus,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  int _activeTabIndex = 0;
  StreamSubscription<Map<String, List<SyllabusModel>>>? _materialsSubscription;
  RealtimeChannel? _lecturerRealtimeChannel;
  String? _resolvedImageUrl;
  String? _resolvedDescription;
  String? _resolvedLecturer;
  String? _resolvedLecturerAvatarUrl;
  String? _lecturerId;
  late bool _isLoading;

  String _lecturerInitials(String name) {
    final clean = name
        .replaceAll(RegExp(r'\b(Dr\.?|Prof\.?|Ir\.?|S\.T\.?|S\.Kom\.?|M\.Kom\.?|M\.T\.?|M\.Sc\.?)\b', caseSensitive: false), '')
        .trim();
    final parts = clean.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'DS';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _resolvedImageUrl = widget.imageUrl;
    _resolvedDescription = widget.description;
    _resolvedLecturer = widget.lecturerName;
    _resolvedLecturerAvatarUrl = AuthService.instance.resolveAvatarUrl(widget.lecturerAvatarUrl);
    final hasCustomSyllabi =
        !identical(widget.syllabi, SyllabusModel.dummySyllabus);
    _isLoading = SupabaseConfig.client != null &&
        !hasCustomSyllabi &&
        _effectiveSyllabi.isEmpty &&
        !DatabaseService.instance.hasMaterialsLoadedForCourse(widget.courseCode);
    _subscribeCourseAndLecturerRealtime();
    _loadInitialData();
    _materialsSubscription = DatabaseService.instance.materialsStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadInitialData() async {
    try {
      await Future.wait([
        DatabaseService.instance.refreshMaterialsForCourse(widget.courseCode),
        _loadCourseMetadata(),
      ]).timeout(const Duration(seconds: 6));
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _subscribeCourseAndLecturerRealtime() {
    final client = SupabaseConfig.client;
    if (client == null) return;
    final codeNorm = widget.courseCode.trim().toUpperCase();
    _lecturerRealtimeChannel = client
        .channel('course_detail_sync_$codeNorm')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'courses',
          callback: (_) => _loadCourseMetadata(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'profiles',
          callback: (payload) {
            final changedId = payload.newRecord['id']?.toString();
            if (_lecturerId == null || changedId == _lecturerId) {
              _loadCourseMetadata();
            }
          },
        )
        .subscribe();
  }

  Future<void> _loadCourseMetadata() async {
    final codeNorm = widget.courseCode.trim().toUpperCase();
    for (final c in CourseModel.dummyList) {
      if (c.code.trim().toUpperCase() == codeNorm) {
        if ((_resolvedImageUrl ?? '').trim().isEmpty) {
          _resolvedImageUrl = c.imageUrl;
        }
        if ((_resolvedDescription ?? '').trim().isEmpty && c.description.isNotEmpty) {
          _resolvedDescription = c.description;
        }
        break;
      }
    }
    try {
      final direct = await DatabaseService.instance.fetchCourseByCode(widget.courseCode);
      CourseModel? matched = direct;
      if (matched == null) {
        final courses = await DatabaseService.instance.fetchCourses();
        for (final c in courses) {
          if (c.code.trim().toUpperCase() == codeNorm) {
            matched = c;
            break;
          }
        }
      }
      if (!mounted || matched == null) return;
      final c = matched;
      final avatarResolved = AuthService.instance.resolveAvatarUrl(c.lecturerAvatarUrl);
      setState(() {
        _lecturerId = c.dosenId;
        if (c.imageUrl.trim().isNotEmpty) {
          _resolvedImageUrl = c.imageUrl;
        }
        if (c.description.trim().isNotEmpty) {
          _resolvedDescription = c.description;
        }
        if (c.lecturer.trim().isNotEmpty && c.lecturer != 'Dosen Pengampu') {
          _resolvedLecturer = c.lecturer;
        }
        _resolvedLecturerAvatarUrl =
            (avatarResolved != null && avatarResolved.isNotEmpty) ? avatarResolved : null;
      });
    } catch (_) {}
  }

  String get _effectiveImageUrl {
    final candidate = (_resolvedImageUrl ?? widget.imageUrl ?? '').trim();
    if (candidate.isNotEmpty) return candidate;
    return 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900&auto=format&fit=crop&q=80';
  }

  String get _effectiveSubtitle {
    final desc = (_resolvedDescription ?? widget.description ?? '').trim();
    if (desc.isNotEmpty) return '$desc • ${widget.courseCode}';
    return 'Mata Kuliah Program Studi • ${widget.courseCode}';
  }

  String get _effectiveLecturer =>
      (_resolvedLecturer ?? widget.lecturerName).trim().isNotEmpty
          ? (_resolvedLecturer ?? widget.lecturerName)
          : widget.lecturerName;

  @override
  void dispose() {
    _materialsSubscription?.cancel();
    final channel = _lecturerRealtimeChannel;
    if (channel != null) {
      SupabaseConfig.client?.removeChannel(channel);
    }
    super.dispose();
  }

  List<SyllabusModel> get _effectiveSyllabi {
    if (!identical(widget.syllabi, SyllabusModel.dummySyllabus)) {
      return widget.syllabi;
    }
    return DatabaseService.instance.getSyllabusForCourse(widget.courseCode);
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.mainNavigation,
        arguments: 2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final syllabiList = _effectiveSyllabi;
    final completedCount = syllabiList.where((item) {
      return item.status == SyllabusStatus.completed ||
          (item.hasAssignment &&
              DatabaseService.instance.isAssignmentSubmitted(
                courseCode: widget.courseCode,
                topicTitle: item.title,
                weekLabel: item.weekLabel,
                materialId: '${widget.courseCode.trim().toUpperCase()}_week_${item.weekNumber}',
              ));
    }).length;

    if (_isLoading && syllabiList.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppTopBar(
          showBack: true,
          onBack: _handleBack,
        ),
        body: const CourseDetailSkeleton(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        showBack: true,
        onBack: _handleBack,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-bleed Course Header Banner matching the Course Card image
            SizedBox(
              width: double.infinity,
              height: 220,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    imageUrl: _effectiveImageUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(40),
                          Colors.transparent,
                          Colors.black.withAlpha(110),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Course Header Information
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    widget.courseName,
                    style: AppTypography.headlineLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _effectiveSubtitle,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Lecturer Profile Row Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppDimensions.roundedMd,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: (_resolvedLecturerAvatarUrl != null &&
                                  _resolvedLecturerAvatarUrl!.trim().isNotEmpty)
                              ? ClipOval(
                                  child: AppNetworkImage(
                                    imageUrl: _resolvedLecturerAvatarUrl!,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    placeholderIcon: Icons.person_rounded,
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    _lecturerInitials(_effectiveLecturer),
                                    style: AppTypography.labelMd.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _effectiveLecturer,
                                style: AppTypography.labelMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text('Dosen Pengampu', style: AppTypography.bodySm),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Tab Navigation Pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTabPill(index: 0, label: 'Materi (${syllabiList.length})'),
                      _buildTabPill(index: 1, label: 'Pengumuman'),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.space2Xl),

                  if (_activeTabIndex == 1) ...[
                    // List of Course Announcements
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('Pengumuman Kelas', style: AppTypography.h2.copyWith(fontSize: 18)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            '3 Pengumuman',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimensions.spaceMd),

                    _buildAnnouncementCard(
                      title: 'Perpindahan Ruang Kuliah Tatap Muka Minggu ke-3',
                      date: 'Kemarin, 14:20 WIB',
                      author: _effectiveLecturer,
                      tag: 'Penting',
                      tagVariant: BadgeVariant.warning,
                      content:
                          'Diberitahukan kepada seluruh mahasiswa peserta mata kuliah ${widget.courseName}, perkuliahan pertemuan tatap muka besok dipindahkan ke Laboratorium Komputasi Gedung C lantai 2. Harap membawa laptop yang telah terpasang software pendukung.',
                    ),

                    const SizedBox(height: AppDimensions.spaceMd),

                    _buildAnnouncementCard(
                      title: 'Perpanjangan Batas Pengumpulan Tugas Modul 1',
                      date: '3 hari lalu',
                      author: _effectiveLecturer,
                      tag: 'Akademik',
                      tagVariant: BadgeVariant.primary,
                      content:
                          'Berdasarkan evaluasi dan masukan dari perwakilan kelas, batas waktu penyerahan laporan tugas diperpanjang hingga Minggu pukul 23:59 WIB. Pastikan format berkas PDF/DOCX (maks. 15MB).',
                    ),

                    const SizedBox(height: AppDimensions.spaceMd),

                    _buildAnnouncementCard(
                      title: 'Rilis Slide Materi Tambahan & Referensi E-Book',
                      date: '1 minggu lalu',
                      author: _effectiveLecturer,
                      tag: 'Info Materi',
                      tagVariant: BadgeVariant.neutral,
                      content:
                          'Materi pengayaan mengenai studi kasus implementasi algoritma telah diunggah pada tab Silabus. Mahasiswa diharapkan membaca bab 3 sebelum sesi diskusi interaktif dimulai.',
                    ),

                    const SizedBox(height: AppDimensions.space4Xl),
                  ] else ...[
                    // Progress Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Materi Perkuliahan', style: AppTypography.h2.copyWith(fontSize: 18)),
                              const SizedBox(height: 2),
                              Text('Kurikulum semester ganjil', style: AppTypography.bodySm),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text('$completedCount / ${syllabiList.length} Selesai', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimensions.spaceLg),

                    // Weekly Curriculum List
                    if (syllabiList.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.menu_book_outlined, size: 36, color: AppColors.textSecondary),
                            const SizedBox(height: 10),
                            Text(
                              'Belum ada materi kuliah',
                              style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Dosen pengampu belum mengunggah silabus atau materi untuk mata kuliah ini.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: syllabiList.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                      itemBuilder: (context, index) {
                        final item = syllabiList[index];
                        final matId = '${widget.courseCode.trim().toUpperCase()}_week_${item.weekNumber}';
                        final isSubmitted = item.hasAssignment &&
                            DatabaseService.instance.isAssignmentSubmitted(
                              courseCode: widget.courseCode,
                              topicTitle: item.title,
                              weekLabel: item.weekLabel,
                              materialId: matId,
                            );
                        return WeeklySyllabusCard(
                          syllabus: item,
                          isSubmittedOverride: isSubmitted,
                          onTap: () async {
                            await Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (_) => MaterialDetailScreen(
                                  courseTitle: widget.courseName,
                                  courseCode: widget.courseCode,
                                  weekLabel: item.weekLabel,
                                  topicTitle: item.title,
                                  weekNumber: item.weekNumber,
                                ),
                              ),
                            );
                            if (mounted) {
                              setState(() {});
                            }
                          },
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.space4Xl),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTabPill({required int index, required String label}) {
    final isActive = _activeTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: AppDimensions.roundedFull,
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard({
    required String title,
    required String date,
    required String author,
    required String tag,
    required BadgeVariant tagVariant,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(label: tag, variant: tagVariant),
                Text(date, style: AppTypography.bodySm.copyWith(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTypography.labelLg.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.primaryDark),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  author,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
