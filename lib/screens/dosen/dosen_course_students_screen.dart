import 'package:flutter/material.dart';
import '../../core/models/course_enrollment_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/status_badge.dart';

class DosenCourseStudentsScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;

  const DosenCourseStudentsScreen({
    super.key,
    required this.courseName,
    required this.courseCode,
  });

  @override
  State<DosenCourseStudentsScreen> createState() => _DosenCourseStudentsScreenState();
}

class _DosenCourseStudentsScreenState extends State<DosenCourseStudentsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = true;
  List<EnrolledStudentModel> _students = const [];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    try {
      final list = await DatabaseService.instance.fetchCourseStudents(widget.courseCode);
      if (!mounted) return;
      setState(() {
        _students = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  List<EnrolledStudentModel> get _filteredStudents {
    if (_searchQuery.trim().isEmpty) return _students;
    final q = _searchQuery.trim().toLowerCase();
    return _students.where((s) {
      return s.namaLengkap.toLowerCase().contains(q) ||
          s.nim.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q) ||
          s.programStudi.toLowerCase().contains(q);
    }).toList();
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Semester Aktif';
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStudents;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'Data Mahasiswa',
        subtitle: '${widget.courseName} • ${widget.courseCode}',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
        trailingActions: [
          IconButton(
            tooltip: 'Muat ulang data mahasiswa',
            icon: const Icon(Icons.refresh_rounded, size: 20, color: AppColors.textPrimary),
            onPressed: _loadStudents,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenMargin,
                10,
                AppDimensions.screenMargin,
                12,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(color: AppColors.primary.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.groups_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_students.length} Mahasiswa Mengambil Kursus',
                                style: AppTypography.labelLg.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Daftar peserta aktif pada mata kuliah ${widget.courseName} (${widget.courseCode}).',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: AppTypography.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Cari nama mahasiswa, NIM, atau email...',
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
                      fillColor: AppColors.surface,
                      filled: true,
                      border: const OutlineInputBorder(
                        borderRadius: AppDimensions.roundedMd,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const StudentListSkeleton()
                  : filtered.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.person_off_outlined, size: 48, color: AppColors.textSecondary),
                                const SizedBox(height: 12),
                                Text(
                                  _students.isEmpty
                                      ? 'Belum ada mahasiswa terdaftar'
                                      : 'Mahasiswa tidak ditemukan',
                                  style: AppTypography.h2.copyWith(fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _students.isEmpty
                                      ? 'Mahasiswa yang mengambil kursus ${widget.courseCode} akan otomatis tampil di halaman ini.'
                                      : 'Coba gunakan kata kunci pencarian lain.',
                                  style: AppTypography.bodySm,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(AppDimensions.screenMargin),
                          itemCount: filtered.length,
                          separatorBuilder: (_, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final student = filtered[index];
                            return Container(
                              padding: const EdgeInsets.all(AppDimensions.spaceMd),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: AppDimensions.roundedMd,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primarySubtle,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      student.initials,
                                      style: AppTypography.labelMd.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                student.namaLengkap,
                                                style: AppTypography.labelLg.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            StatusBadge(
                                              label: '${student.submittedCount} Tugas',
                                              variant: student.submittedCount > 0
                                                  ? BadgeVariant.success
                                                  : BadgeVariant.neutral,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'NIM: ${student.nim} • ${student.email}',
                                          style: AppTypography.bodySm.copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.surface,
                                                borderRadius: AppDimensions.roundedFull,
                                              ),
                                              child: Text(
                                                student.programStudi,
                                                style: AppTypography.labelSm.copyWith(
                                                  color: AppColors.textSecondary,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.surface,
                                                borderRadius: AppDimensions.roundedFull,
                                              ),
                                              child: Text(
                                                'Terdaftar: ${_formatDate(student.enrolledAt)}',
                                                style: AppTypography.labelSm.copyWith(
                                                  color: AppColors.textSecondary,
                                                  fontSize: 10,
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
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
