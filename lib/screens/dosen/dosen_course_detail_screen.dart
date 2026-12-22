import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_model.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/status_popup.dart';
import '../../widgets/dosen/edit_course_bottom_sheet.dart';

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
  late bool _isLoading;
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
    _syllabusList = List.from(DatabaseService.instance.getSyllabusForCourse(widget.courseCode));
    _isLoading = SupabaseConfig.client != null &&
        _syllabusList.isEmpty &&
        !DatabaseService.instance.hasMaterialsLoadedForCourse(widget.courseCode);
    _refreshSyllabusFromServer();
    _materialsSubscription = DatabaseService.instance.materialsStream.listen((_) {
      if (mounted) _loadSyllabus();
    });
  }

  Future<void> _refreshSyllabusFromServer() async {
    try {
      final results = await Future.wait([
        DatabaseService.instance.refreshMaterialsForCourse(widget.courseCode),
        DatabaseService.instance.fetchCourseByCode(widget.courseCode),
      ]).timeout(const Duration(seconds: 6));
      final matched = results[1] as CourseModel?;
      if (matched != null && mounted) {
        setState(() {
          _courseName = matched.title;
          if (matched.imageUrl.isNotEmpty) _imageUrl = matched.imageUrl;
          _studentCount = matched.studentCount;
          _courseDescription = matched.description;
          if (const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu']
              .contains(matched.scheduleDay)) {
            _courseDay = matched.scheduleDay;
          }
          if (matched.scheduleClock.isNotEmpty && matched.scheduleClock != '-') {
            _courseTime = matched.scheduleClock;
          }
          _courseRoom = matched.room;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _syllabusList = List.from(
            DatabaseService.instance.getSyllabusForCourse(widget.courseCode),
          );
        });
      }
    }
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
    final result = await showModalBottomSheet<EditedCourseResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => EditCourseBottomSheet(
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
    final appBar = AppTopBar(
      showBack: true,
      onBack: () => Navigator.of(context).pop(),
    );

    if (_isLoading && _syllabusList.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBar,
        body: const CourseDetailSkeleton(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCourseBanner(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppDimensions.spaceLg),
                    _buildCourseHeader(),
                    const SizedBox(height: AppDimensions.spaceLg),
                    _buildActionButtons(),
                    const SizedBox(height: AppDimensions.spaceMd),
                    if (_syllabusList.isEmpty)
                      _buildEmptySyllabus()
                    else
                      for (int index = 0; index < _syllabusList.length; index++) ...[
                        if (index > 0) const SizedBox(height: AppDimensions.spaceMd),
                        _buildSyllabusCard(_syllabusList[index], index),
                      ],
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseBanner() {
    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(imageUrl: _imageUrl, fit: BoxFit.cover),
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
    );
  }

  Widget _buildCourseHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MetaPill(
              label: widget.courseCode,
              bg: AppColors.primarySubtle,
              fg: AppColors.primaryDark,
              weight: FontWeight.w700,
            ),
            _MetaPill(
              label: widget.sks,
              bg: AppColors.surface,
              fg: AppColors.textSecondary,
              weight: FontWeight.w600,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: const BoxDecoration(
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
      ],
    );
  }

  Widget _buildActionButtons() {
    void openSubmissions() {
      Navigator.of(context).pushNamed(
        AppRoutes.dosenSubmissions,
        arguments: {'courseName': _courseName, 'courseCode': widget.courseCode},
      );
    }

    void openStudents() {
      Navigator.of(context).pushNamed(
        AppRoutes.dosenCourseStudents,
        arguments: {'courseName': _courseName, 'courseCode': widget.courseCode},
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kelola Silabus Mingguan', style: AppTypography.h2.copyWith(fontSize: 18)),
        const SizedBox(height: 2),
        Text('${_syllabusList.length} Sesi Terjadwal', style: AppTypography.bodySm),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _CmsActionButton(
                label: 'Nilai Tugas',
                icon: Icons.rate_review_outlined,
                onPressed: openSubmissions,
                borderColor: AppColors.primary,
                fgColor: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CmsActionButton(
                label: 'Tambah Tugas',
                icon: Icons.add_task_rounded,
                onPressed: _navigateToAddAssignment,
                filled: true,
                fgColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _CmsActionButton(
                label: 'Tambah Materi',
                icon: Icons.library_add_outlined,
                onPressed: () => _navigateToAddMaterial(),
                borderColor: AppColors.border,
                fgColor: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CmsActionButton(
                label: 'Data Mahasiswa',
                icon: Icons.groups_rounded,
                onPressed: openStudents,
                borderColor: AppColors.primary,
                bgColor: AppColors.primarySubtle.withAlpha(120),
                fgColor: AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptySyllabus() {
    return Container(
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
          Text(
            'Tekan tombol di bawah untuk membuat silabus atau materi baru.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async => _navigateToAddMaterial(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(0, 40),
            ),
            child: const Text(
              'Tambah Materi',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyllabusCard(SyllabusModel item, int index) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(item.weekLabel, style: AppTypography.bodySm),
                      hasAssignment
                          ? const StatusBadge(label: 'Ada Tugas', variant: BadgeVariant.warning)
                          : const StatusBadge(label: 'Materi Kuliah', variant: BadgeVariant.primary),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, size: 20, color: AppColors.textSecondary),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.all(6),
                        minimumSize: const Size(32, 32),
                      ),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      tooltip: 'Edit Materi',
                      onPressed: () => _navigateToEditMaterial(item, index),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.all(6),
                        minimumSize: const Size(32, 32),
                      ),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
                _SyllabusCardAction(
                  icon: Icons.visibility_outlined,
                  label: 'Lihat Detail',
                  onPressed: openDetail,
                ),
                if (hasAssignment)
                  _SyllabusCardAction(
                    icon: Icons.rate_review_outlined,
                    label: 'Periksa Tugas',
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.dosenSubmissions,
                      arguments: {'courseName': _courseName, 'courseCode': widget.courseCode},
                    ),
                  ),
                _SyllabusCardAction(
                  icon: Icons.upload_file_rounded,
                  label: '+ Unggah Berkas',
                  onPressed: () => _navigateToAddMaterial(defaultWeek: item.weekNumber),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final FontWeight weight;

  const _MetaPill({
    required this.label,
    required this.bg,
    required this.fg,
    required this.weight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: AppDimensions.roundedFull),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fg, fontWeight: weight),
      ),
    );
  }
}

class _CmsActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;
  final Color? borderColor;
  final Color? bgColor;
  final Color fgColor;

  const _CmsActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.borderColor,
    this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    final child = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fgColor, fontWeight: FontWeight.w700),
      ),
    );
    if (filled) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: fgColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(0, 38),
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
        ),
        icon: Icon(icon, size: 17, color: fgColor),
        label: child,
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: borderColor ?? AppColors.border, width: 1.2),
        backgroundColor: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: const Size(0, 38),
        shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
      ),
      icon: Icon(icon, size: 16, color: fgColor),
      label: child,
    );
  }
}

class _SyllabusCardAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _SyllabusCardAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: const Size(0, 30),
      ),
      icon: Icon(icon, size: 15, color: AppColors.primary),
      label: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
