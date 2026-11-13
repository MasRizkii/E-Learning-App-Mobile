import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/picked_file_bytes.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/status_popup.dart';

class DosenCourseDetailScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String sks;
  final String imageUrl;
  final int studentCount;

  const DosenCourseDetailScreen({
    super.key,
    required this.courseName,
    required this.courseCode,
    this.sks = '3 SKS',
    this.imageUrl = 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900&auto=format&fit=crop&q=80',
    this.studentCount = 0,
  });

  @override
  State<DosenCourseDetailScreen> createState() => _DosenCourseDetailScreenState();
}

class _DosenCourseDetailScreenState extends State<DosenCourseDetailScreen> {
  List<SyllabusModel> _syllabusList = [];
  StreamSubscription<Map<String, List<SyllabusModel>>>? _materialsSubscription;
  late String _courseName;
  late String _imageUrl;
  late int _studentCount;
  String _courseDescription = '';
  String _courseDay = 'Senin';
  String _courseTime = '08:00 - 10:30 WIB';
  String _courseRoom = '';

  @override
  void initState() {
    super.initState();
    _courseName = widget.courseName;
    _imageUrl = widget.imageUrl;
    _studentCount = widget.studentCount;
    _loadSyllabus();
    _refreshSyllabusFromServer();
    _materialsSubscription = DatabaseService.instance.materialsStream.listen((_) {
      if (mounted) _loadSyllabus();
    });
  }

  Future<void> _refreshSyllabusFromServer() async {
    await DatabaseService.instance.refreshMaterials();
    try {
      final courses = await DatabaseService.instance.fetchCourses();
      final match = courses.where(
        (c) => c.courseCode.trim().toUpperCase() == widget.courseCode.trim().toUpperCase(),
      );
      if (match.isNotEmpty && mounted) {
        final c = match.first;
        setState(() {
          _courseName = c.title;
          if (c.imageUrl.isNotEmpty) _imageUrl = c.imageUrl;
          _studentCount = c.studentCount;
          _courseDescription = c.description;
          if (const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'].contains(c.scheduleDay)) {
            _courseDay = c.scheduleDay;
          }
          if (c.scheduleClock.isNotEmpty && c.scheduleClock != '-') {
            _courseTime = c.scheduleClock;
          }
          _courseRoom = c.room;
        });
      }
    } catch (_) {}
    if (mounted) _loadSyllabus();
  }

  @override
  void dispose() {
    _materialsSubscription?.cancel();
    super.dispose();
  }

  void _loadSyllabus() {
    setState(() {
      _syllabusList = List.from(DatabaseService.instance.getSyllabusForCourse(widget.courseCode));
    });
  }

  Future<void> _editCourse() async {
    final result = await showModalBottomSheet<_EditedCourseResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditCourseBottomSheet(
        parentContext: context,
        courseCode: widget.courseCode,
        initialTitle: _courseName,
        initialDescription: _courseDescription,
        initialImageUrl: _imageUrl,
        initialDay: _courseDay,
        initialTime: _courseTime,
        initialRoom: _courseRoom,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _courseName = result.title;
      _courseDescription = result.description;
      _imageUrl = result.imageUrl;
      _courseDay = result.day;
      _courseTime = result.time;
      _courseRoom = result.room;
    });
    await showAppStatusPopup(
      context: context,
      title: 'Kursus Diperbarui',
      message: 'Perubahan informasi mata kuliah berhasil disimpan.',
      type: AppStatusPopupType.success,
    );
  }

  void _navigateToAddMaterial({int? defaultWeek}) async {
    final nextWeek = defaultWeek ?? (
      _syllabusList.isNotEmpty
        ? (_syllabusList.map((e) => e.weekNumber).reduce((a, b) => a > b ? a : b) + 1)
        : 1
    );

    final result = await Navigator.of(context).pushNamed(
      AppRoutes.createMaterial,
      arguments: {
        'courseName': _courseName,
        'courseCode': widget.courseCode,
        'existingSyllabus': defaultWeek != null
            ? _syllabusList.firstWhere(
                (e) => e.weekNumber == defaultWeek,
                orElse: () => SyllabusModel(
                  weekNumber: nextWeek,
                  date: '${nextWeek * 7} Sep 2026',
                  title: 'Materi Perkuliahan Minggu $nextWeek',
                  description: 'Topik pembelajaran silabus sesi perkuliahan minggu $nextWeek.',
                  status: SyllabusStatus.active,
                ),
              )
            : null,
      },
    );

    if (result is SyllabusModel) {
      try {
        await DatabaseService.instance.saveCourseMaterial(
          courseCode: widget.courseCode,
          courseTitle: _courseName,
          material: result,
        );
      } catch (error) {
        if (!mounted) return;
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Menyimpan Materi',
          message: 'Materi belum tersimpan di server: $error',
          type: AppStatusPopupType.error,
        );
        return;
      }
      _loadSyllabus();
      await _refreshSyllabusFromServer();

      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Materi Tersimpan',
        message: 'Materi Minggu ke-${result.weekNumber} "${result.title}" berhasil disimpan!',
        type: AppStatusPopupType.success,
      );
    }
  }

  void _navigateToAddAssignment() async {
    if (_syllabusList.isEmpty) {
      await showAppStatusPopup(
        context: context,
        title: 'Belum Ada Materi',
        message: 'Tambahkan materi terlebih dahulu sebelum membuat tugas.',
        type: AppStatusPopupType.warning,
      );
      return;
    }
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.createAssignment,
      arguments: {
        'courseName': widget.courseName,
        'courseCode': widget.courseCode,
        'availableWeeks': _syllabusList.map((item) => item.weekNumber).toList(),
        'initialWeek': _syllabusList.isNotEmpty ? _syllabusList.last.weekNumber : 1,
      },
    );

    if (result != null && result is Map<String, dynamic>) {
      final weekNum = result['weekNumber'] as int? ?? 3;
      final title = result['title'] as String? ?? 'Tugas Baru';
      final deadline = result['deadline'] as String?;
      final description = result['description'] as String?;
      final attachmentFile = result['attachmentFile'] as String?;
      final attachmentSize = result['attachmentSize'] as String?;
      final attachmentUrl = result['attachmentUrl'] as String?;
      final rawFormats = result['allowedFormats'];
      final String? allowedFormatsStr = rawFormats is List
          ? rawFormats
              .map((e) => e.toString().trim().toUpperCase())
              .where((e) => e.isNotEmpty)
              .join(', ')
          : rawFormats?.toString();
      final maxFileSizeStr = result['maxFileSize'] as String?;
      final existingIdx = _syllabusList.indexWhere((e) => e.weekNumber == weekNum);
      final SyllabusModel updated;
      if (existingIdx >= 0) {
        final old = _syllabusList[existingIdx];
        updated = old.copyWith(
          status: SyllabusStatus.active,
          hasAssignment: true,
          deadline: deadline,
          assignmentTitle: title,
          assignmentDescription: description,
          assignmentFileName: attachmentFile ?? old.assignmentFileName,
          assignmentFileSize: attachmentSize ?? old.assignmentFileSize,
          assignmentFileUrl: attachmentUrl ?? old.assignmentFileUrl,
          assignmentAllowedFormats: allowedFormatsStr ?? old.assignmentAllowedFormats,
          assignmentMaxSize: maxFileSizeStr ?? old.assignmentMaxSize,
        );
      } else {
        updated = SyllabusModel(
          weekNumber: weekNum,
          date: deadline ?? '28 Sep 2026',
          title: title,
          description: description ?? 'Tugas perkuliahan minggu $weekNum.',
          status: SyllabusStatus.active,
          hasAssignment: true,
          deadline: deadline,
          assignmentTitle: title,
          assignmentDescription: description,
          assignmentFileName: attachmentFile,
          assignmentFileSize: attachmentSize,
          assignmentFileUrl: attachmentUrl,
          assignmentAllowedFormats: allowedFormatsStr,
          assignmentMaxSize: maxFileSizeStr,
        );
      }

      try {
        await DatabaseService.instance.saveCourseMaterial(
          courseCode: widget.courseCode,
          courseTitle: _courseName,
          material: updated,
          isAssignment: true,
          deadline: deadline,
        );
      } catch (error) {
        if (!mounted) return;
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Menyimpan Tugas',
          message: 'Tugas belum tersimpan di server: $error',
          type: AppStatusPopupType.error,
        );
        return;
      }
      _loadSyllabus();
      await _refreshSyllabusFromServer();

      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Tugas Dipublikasikan',
        message: 'Tugas "$title" berhasil dipublikasikan untuk mahasiswa!',
        type: AppStatusPopupType.success,
      );
    }
  }

  void _navigateToEditMaterial(SyllabusModel item, int index) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.createMaterial,
      arguments: {
        'courseName': _courseName,
        'courseCode': widget.courseCode,
        'existingSyllabus': item,
      },
    );

    if (result is SyllabusModel) {
      try {
        await DatabaseService.instance.saveCourseMaterial(
          courseCode: widget.courseCode,
          courseTitle: _courseName,
          material: result,
        );
      } catch (error) {
        if (!mounted) return;
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Memperbarui Materi',
          message: 'Perubahan materi belum tersimpan: $error',
          type: AppStatusPopupType.error,
        );
        return;
      }
      _loadSyllabus();
      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Materi Diperbarui',
        message: 'Materi Minggu ke-${result.weekNumber} "${result.title}" berhasil diperbarui!',
        type: AppStatusPopupType.success,
      );
    }
  }

  void _confirmDelete(SyllabusModel item, int index) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
          title: Text('Hapus Materi Minggu ${item.weekNumber}?', style: AppTypography.h2),
          content: Text(
            'Materi "${item.title}" beserta tugas yang terkait akan dihapus dari kursus ini.',
            style: AppTypography.bodyMd,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text('Batal', style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogCtx);
                navigator.pop();
                try {
                  await DatabaseService.instance.deleteCourseMaterial(
                    courseCode: widget.courseCode,
                    weekNumber: item.weekNumber,
                  );
                  if (!mounted) return;
                  setState(() {
                    _syllabusList.removeWhere((s) => s.weekNumber == item.weekNumber);
                  });
                  await showAppStatusPopup(
                    context: context,
                    title: 'Materi Dihapus',
                    message: 'Materi Minggu ${item.weekNumber} berhasil dihapus.',
                    type: AppStatusPopupType.info,
                  );
                } catch (e) {
                  if (!mounted) return;
                  await showAppStatusPopup(
                    context: context,
                    title: 'Gagal Menghapus Materi',
                    message: 'Gagal menghapus materi: $e',
                    type: AppStatusPopupType.error,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text('Hapus', style: AppTypography.labelMd.copyWith(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      floatingActionButton: null,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-bleed Cover Banner with Floating Edit Button
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppNetworkImage(
                        imageUrl: _imageUrl,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withAlpha(60),
                              Colors.transparent,
                              Colors.black.withAlpha(120),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  right: AppDimensions.screenMarginMobile,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: IconButton(
                          icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
                          tooltip: 'Edit kursus',
                          onPressed: _editCourse,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Course Details Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLg),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          widget.courseCode,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          widget.sks,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people_rounded, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '$_studentCount Mahasiswa',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    _courseName,
                    style: AppTypography.headlineLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // CMS Action Bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kelola Silabus Mingguan', style: AppTypography.h2.copyWith(fontSize: 18)),
                      const SizedBox(height: 2),
                      Text('${_syllabusList.length} Sesi Terjadwal', style: AppTypography.bodySm),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.dosenSubmissions,
                                  arguments: {
                                    'courseName': _courseName,
                                    'courseCode': widget.courseCode,
                                  },
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primary, width: 1.2),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                minimumSize: const Size(0, 38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                              ),
                              icon: const Icon(Icons.rate_review_outlined, size: 16, color: AppColors.primaryDark),
                              label: Text(
                                'Nilai Tugas',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _navigateToAddAssignment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: const Size(0, 38),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                              ),
                              icon: const Icon(Icons.add_task_rounded, size: 17, color: Colors.white),
                              label: Text(
                                'Tambah Tugas',
                                style: AppTypography.labelSm.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _navigateToAddMaterial(),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border, width: 1.2),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: const Size(0, 38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                              ),
                              icon: const Icon(Icons.library_add_outlined, size: 16, color: AppColors.textPrimary),
                              label: Text(
                                'Tambah Materi',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.dosenCourseStudents,
                                  arguments: {
                                    'courseName': _courseName,
                                    'courseCode': widget.courseCode,
                                  },
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primary, width: 1.2),
                                backgroundColor: AppColors.primarySubtle.withAlpha(120),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: const Size(0, 38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                              ),
                              icon: const Icon(Icons.groups_rounded, size: 16, color: AppColors.primaryDark),
                              label: Text(
                                'Data Mahasiswa',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceMd),

                  // Weekly List with Edit & Delete Actions
                  if (_syllabusList.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.menu_book_outlined, size: 40, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text('Belum ada materi mingguan', style: AppTypography.h2.copyWith(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Tekan tombol di bawah untuk membuat silabus atau materi baru.', style: AppTypography.bodySm),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () async => _navigateToAddMaterial(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: const Size(0, 40),
                            ),
                            child: const Text('Tambah Materi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    )
                  else
                    for (int index = 0; index < _syllabusList.length; index++) ...[
                      if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                      Builder(builder: (context) {
                        final item = _syllabusList[index];
                        final hasAssignment = item.hasAssignment;

                        void openDetail() {
                          Navigator.of(context).pushNamed(
                            AppRoutes.materialDetail,
                            arguments: {
                              'courseTitle': _courseName,
                              'courseCode': widget.courseCode,
                              'weekLabel': item.weekLabel,
                              'topicTitle': item.title,
                              'weekNumber': item.weekNumber,
                              'isLecturerPreview': true,
                            },
                          );
                        }

                        return InkWell(
                          onTap: openDetail,
                          borderRadius: AppDimensions.roundedMd,
                          child: Container(
                            padding: const EdgeInsets.all(AppDimensions.spaceLg),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppDimensions.roundedMd,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(item.weekLabel, style: AppTypography.bodySm),
                                        const SizedBox(width: 8),
                                        hasAssignment
                                            ? const StatusBadge(label: 'Ada Tugas', variant: BadgeVariant.warning)
                                            : const StatusBadge(label: 'Materi Kuliah', variant: BadgeVariant.primary),
                                      ],
                                    ),
                                    // Edit & Delete Action Buttons
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_rounded, size: 20, color: AppColors.textSecondary),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          tooltip: 'Edit Materi',
                                          onPressed: () => _navigateToEditMaterial(item, index),
                                        ),
                                        const SizedBox(width: 12),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          tooltip: 'Hapus Materi',
                                          onPressed: () => _confirmDelete(item, index),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.title,
                                  style: AppTypography.labelLg.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    TextButton.icon(
                                      onPressed: openDetail,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        minimumSize: const Size(0, 30),
                                      ),
                                      icon: const Icon(Icons.visibility_outlined, size: 15, color: AppColors.primary),
                                      label: Text(
                                        'Lihat Detail',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    if (hasAssignment)
                                      TextButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.dosenSubmissions,
                                            arguments: {
                                              'courseName': _courseName,
                                              'courseCode': widget.courseCode,
                                            },
                                          );
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          minimumSize: const Size(0, 30),
                                        ),
                                        icon: const Icon(Icons.rate_review_outlined, size: 15, color: AppColors.primary),
                                        label: Text(
                                          'Periksa Tugas',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    TextButton.icon(
                                      onPressed: () => _navigateToAddMaterial(defaultWeek: item.weekNumber),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        minimumSize: const Size(0, 30),
                                      ),
                                      icon: const Icon(Icons.upload_file_rounded, size: 15, color: AppColors.primary),
                                      label: Text(
                                        '+ Unggah Berkas',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditedCourseResult {
  final String title;
  final String description;
  final String imageUrl;
  final String day;
  final String time;
  final String room;

  const _EditedCourseResult({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.day,
    required this.time,
    required this.room,
  });
}

class _EditCourseBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final String courseCode;
  final String initialTitle;
  final String initialDescription;
  final String initialImageUrl;
  final String initialDay;
  final String initialTime;
  final String initialRoom;

  const _EditCourseBottomSheet({
    required this.parentContext,
    required this.courseCode,
    required this.initialTitle,
    required this.initialDescription,
    required this.initialImageUrl,
    required this.initialDay,
    required this.initialTime,
    required this.initialRoom,
  });

  @override
  State<_EditCourseBottomSheet> createState() => _EditCourseBottomSheetState();
}

class _EditCourseBottomSheetState extends State<_EditCourseBottomSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _timeController;
  late final TextEditingController _roomController;
  late final TextEditingController _enrollmentKeyController;
  late String _selectedDay;
  late String _imageUrl;
  bool _updateEnrollmentKey = false;
  Uint8List? _pickedHeaderBytes;
  String? _pickedHeaderFileName;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descController = TextEditingController(text: widget.initialDescription);
    _timeController = TextEditingController(text: widget.initialTime);
    _roomController = TextEditingController(text: widget.initialRoom);
    _enrollmentKeyController = TextEditingController();
    _selectedDay = widget.initialDay;
    _imageUrl = widget.initialImageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    _enrollmentKeyController.dispose();
    super.dispose();
  }

  Future<void> _pickHeaderImage() async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final file = picked.files.first;
      final bytes = await readPickedFileBytes(file);
      if (bytes == null) {
        setState(() => _errorMessage = 'Berkas foto tidak terbaca. Silakan pilih ulang.');
        return;
      }
      DatabaseService.validateCourseHeaderFile(bytes, file.name);
      setState(() {
        _pickedHeaderBytes = bytes;
        _pickedHeaderFileName = file.name;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceFirst('Invalid argument(s): ', ''));
    }
  }

  Future<void> _saveChanges() async {
    final cleanTitle = _titleController.text.trim();
    if (cleanTitle.isEmpty) {
      setState(() => _errorMessage = 'Nama mata kuliah wajib diisi.');
      return;
    }

    final hasNewPhoto = _pickedHeaderBytes != null && _pickedHeaderFileName != null;
    final hasValidExistingPhoto = DatabaseService.isValidCourseHeaderUri(_imageUrl);
    if (!hasNewPhoto && !hasValidExistingPhoto) {
      setState(
        () => _errorMessage = 'Foto header kursus wajib berformat PNG, JPG, atau JPEG.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      String finalImageUrl = _imageUrl;
      if (hasNewPhoto) {
        finalImageUrl = await DatabaseService.instance.uploadCourseHeaderImage(
          courseCode: widget.courseCode,
          fileBytes: _pickedHeaderBytes!,
          fileName: _pickedHeaderFileName!,
        );
      }

      final profile = AuthService.instance.cachedProfile ?? await AuthService.instance.currentProfile();
      final nextKey = _enrollmentKeyController.text.trim();
      final shouldUpdateKey = _updateEnrollmentKey || nextKey.isNotEmpty;
      await DatabaseService.instance.updateCourseDetails(
        courseCode: widget.courseCode,
        title: cleanTitle,
        description: _descController.text.trim(),
        imageUrl: finalImageUrl,
        day: _selectedDay,
        time: _timeController.text.trim(),
        room: _roomController.text.trim(),
        lecturerName: profile?.namaLengkap,
        enrollmentKey: nextKey,
        updateEnrollmentKey: shouldUpdateKey,
      );

      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).pop(
        _EditedCourseResult(
          title: cleanTitle,
          description: _descController.text.trim(),
          imageUrl: finalImageUrl,
          day: _selectedDay,
          time: _timeController.text.trim(),
          room: _roomController.text.trim(),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Gagal memperbarui kursus: $e';
        });
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Memperbarui Kursus',
          message: 'Gagal memperbarui kursus: $e',
          type: AppStatusPopupType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.screenMargin,
          14,
          AppDimensions.screenMargin,
          MediaQuery.of(context).viewInsets.bottom + AppDimensions.space2Xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Edit Kursus & Silabus', style: AppTypography.h2),
            const SizedBox(height: 4),
            Text(
              'Perbarui identitas kelas, jadwal, ruangan, dan foto header (PNG/JPG/JPEG, Maks 15 MB).',
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Header Photo Picker (PNG/JPG/JPEG only)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Foto Header Kursus *', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                Text('Wajib PNG / JPG / JPEG', style: AppTypography.labelSm.copyWith(color: AppColors.primaryDark, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 132,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(
                  color: _errorMessage != null && _pickedHeaderBytes == null && !DatabaseService.isValidCourseHeaderUri(_imageUrl)
                      ? AppColors.error
                      : AppColors.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_pickedHeaderBytes != null)
                    Image.memory(_pickedHeaderBytes!, fit: BoxFit.cover)
                  else
                    AppNetworkImage(imageUrl: _imageUrl, fit: BoxFit.cover),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _pickHeaderImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black.withAlpha(185),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 34),
                        shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
                      ),
                      icon: const Icon(Icons.photo_camera_outlined, size: 15, color: Colors.white),
                      label: Text(
                        _pickedHeaderFileName ?? 'Pilih PNG / JPG / JPEG',
                        style: AppTypography.labelSm.copyWith(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            Text('Nama Mata Kuliah', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Contoh: Metode Numerik',
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),

            const SizedBox(height: 14),
            Text('Deskripsi Kursus', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Tuliskan deskripsi singkat mata kuliah...',
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),

            const SizedBox(height: 14),
            Text('Jadwal Perkuliahan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedDay,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu']
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDay = v ?? _selectedDay),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _timeController,
                    decoration: const InputDecoration(
                      hintText: '08:00 - 10:30 WIB',
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Text('Ruangan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _roomController,
              decoration: const InputDecoration(
                hintText: 'Contoh: Lab Komputer 1',
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),

            const SizedBox(height: 14),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              value: _updateEnrollmentKey,
              onChanged: (val) => setState(() => _updateEnrollmentKey = val ?? false),
              title: Text(
                'Atur / Ubah Kunci Pendaftaran',
                style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Centang dan kosongkan kolom di bawah bila ingin menonaktifkan kunci.',
                style: AppTypography.bodySm.copyWith(fontSize: 11),
              ),
            ),
            TextField(
              controller: _enrollmentKeyController,
              onChanged: (val) {
                if (val.trim().isNotEmpty && !_updateEnrollmentKey) {
                  setState(() => _updateEnrollmentKey = true);
                }
              },
              decoration: const InputDecoration(
                hintText: 'Isi kunci pendaftaran baru (opsional)',
                prefixIcon: Icon(Icons.vpn_key_outlined, size: 18),
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: AppDimensions.roundedSm,
                ),
                child: Text(
                  _errorMessage!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.errorText, fontSize: 12),
                ),
              ),
            ],

            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Navigator.of(context).pop();
                          },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
                    ),
                    child: Text('Batal', style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 46),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Simpan Perubahan',
                            style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
