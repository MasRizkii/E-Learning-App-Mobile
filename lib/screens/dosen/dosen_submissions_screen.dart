import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/submission_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/status_popup.dart';

class DosenSubmissionsScreen extends StatefulWidget {
  final String? courseCode;
  final String? courseName;

  const DosenSubmissionsScreen({
    super.key,
    this.courseCode,
    this.courseName,
  });

  @override
  State<DosenSubmissionsScreen> createState() => _DosenSubmissionsScreenState();
}

class _DosenSubmissionsScreenState extends State<DosenSubmissionsScreen> {
  int _selectedFilterIndex = 0; // 0: Semua, 1: Perlu Dinilai, 2: Sudah Dinilai
  String? _selectedCourseCode;

  final List<String> _filterTabs = const ['Semua', 'Perlu Dinilai', 'Sudah Dinilai'];

  @override
  void initState() {
    super.initState();
    _selectedCourseCode = widget.courseCode;
  }

  bool _matchesCourse(SubmissionModel s) {
    if (_selectedCourseCode == null ||
        _selectedCourseCode!.trim().isEmpty ||
        _selectedCourseCode!.toUpperCase() == 'SEMUA') {
      return true;
    }
    return s.courseCode.trim().toUpperCase() == _selectedCourseCode!.trim().toUpperCase();
  }

  void _openGradingModal(SubmissionModel submission) {
    final gradeController = TextEditingController(
      text: submission.grade != null ? submission.grade!.toStringAsFixed(0) : '',
    );
    final feedbackController = TextEditingController(
      text: submission.feedback ?? '',
    );

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLg)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag Handle
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Title & Student Info
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Penilaian Tugas Mahasiswa',
                                  style: AppTypography.h2.copyWith(fontSize: 18),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${submission.studentName} (${submission.studentNim.trim().isNotEmpty ? submission.studentNim.trim() : 'NIM belum diisi'})',
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Text(
                                submission.courseCode,
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        Container(height: 1, color: AppColors.border),
                        const SizedBox(height: 16),

                        // Grade Input
                        Text('Nilai Tugas (Skala 0 - 100)', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: gradeController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: AppTypography.h2.copyWith(fontSize: 22, color: AppColors.primaryDark),
                          decoration: InputDecoration(
                            hintText: 'Contoh: 85',
                            hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
                            filled: true,
                            fillColor: AppColors.surface,
                            prefixIcon: const Icon(Icons.grade_rounded, color: AppColors.primary),
                            suffixText: '/ 100',
                            suffixStyle: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: AppDimensions.roundedSm,
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppDimensions.roundedSm,
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Harap masukkan nilai tugas';
                            }
                            final numVal = double.tryParse(value.trim());
                            if (numVal == null || numVal < 0 || numVal > 100) {
                              return 'Nilai harus berupa angka antara 0 hingga 100';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 10),

                        // Quick Score Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [75, 80, 85, 90, 95, 100].map((score) {
                            return ActionChip(
                              label: Text('$score'),
                              labelStyle: AppTypography.labelSm.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                              backgroundColor: AppColors.primarySubtle,
                              side: BorderSide(color: AppColors.primary.withAlpha(60)),
                              shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
                              onPressed: () {
                                setModalState(() {
                                  gradeController.text = score.toString();
                                });
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),

                        // Feedback Input
                        Text('Masukan & Catatan Dosen', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: feedbackController,
                          maxLines: 3,
                          style: AppTypography.bodyMd,
                          decoration: InputDecoration(
                            hintText: 'Tuliskan apresiasi, koreksi, atau saran perbaikan...',
                            hintStyle: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: AppDimensions.roundedSm,
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppDimensions.roundedSm,
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              final parsedGrade = double.parse(gradeController.text.trim());
                              final feedbackText = feedbackController.text.trim();
                              final sheetNavigator = Navigator.of(sheetCtx);

                              try {
                                await DatabaseService.instance.gradeSubmission(
                                  submissionId: submission.id,
                                  grade: parsedGrade,
                                  feedback: feedbackText.isNotEmpty
                                      ? feedbackText
                                      : 'Tugas telah diperiksa oleh dosen pengampu.',
                                );

                                if (!sheetCtx.mounted) return;
                                sheetNavigator.pop();

                                if (!context.mounted) return;
                                await showAppStatusPopup(
                                  context: context,
                                  title: 'Nilai Berhasil Disimpan',
                                  message: 'Nilai untuk ${submission.studentName} berhasil disimpan secara realtime!',
                                  type: AppStatusPopupType.success,
                                );
                              } catch (e) {
                                if (!sheetCtx.mounted) return;
                                await showAppStatusPopup(
                                  context: sheetCtx,
                                  title: 'Gagal Menyimpan Nilai',
                                  message: 'Gagal menyimpan nilai ke server: $e',
                                  type: AppStatusPopupType.error,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
                            ),
                            icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                            label: Text(
                              'Simpan & Kirim Nilai',
                              style: AppTypography.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        title: 'Penilaian Tugas',
        subtitle: widget.courseName ?? 'Semua Mata Kuliah Diampu',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Active Course Filter Banner if active
            if (_selectedCourseCode != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: 8),
                color: AppColors.surface,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.filter_alt_rounded, size: 14, color: AppColors.primaryDark),
                          const SizedBox(width: 4),
                          Text(
                            'Filter: $_selectedCourseCode',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => setState(() => _selectedCourseCode = null),
                      icon: const Icon(Icons.clear_rounded, size: 14, color: AppColors.primary),
                      label: Text(
                        'Tampilkan Semua Mata Kuliah',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Horizontal Filter Tabs
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: 12),
              child: StreamBuilder<List<SubmissionModel>>(
                stream: DatabaseService.instance.submissionsStream,
                initialData: DatabaseService.instance.currentSubmissions,
                builder: (context, snapshot) {
                  final all = snapshot.data ?? [];
                  final filteredByCourse = all.where(_matchesCourse).toList();

                  final pendingCount = filteredByCourse.where((s) => !s.isGraded).length;
                  final gradedCount = filteredByCourse.where((s) => s.isGraded).length;

                  final counts = [filteredByCourse.length, pendingCount, gradedCount];

                  return Row(
                    children: List.generate(_filterTabs.length, (index) {
                      final isSelected = _selectedFilterIndex == index;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                          child: InkWell(
                            borderRadius: AppDimensions.roundedFull,
                            onTap: () => setState(() => _selectedFilterIndex = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : AppColors.surface,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _filterTabs[index],
                                    style: AppTypography.labelSm.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white.withAlpha(50) : AppColors.primarySubtle,
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Text(
                                      '${counts[index]}',
                                      style: AppTypography.labelSm.copyWith(
                                        color: isSelected ? Colors.white : AppColors.primaryDark,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),

            // Submissions List with StreamBuilder
            Expanded(
              child: StreamBuilder<List<SubmissionModel>>(
                stream: DatabaseService.instance.submissionsStream,
                initialData: DatabaseService.instance.currentSubmissions,
                builder: (context, snapshot) {
                  final all = snapshot.data ?? [];
                  var list = all.where(_matchesCourse).toList();

                  if (_selectedFilterIndex == 1) {
                    list = list.where((s) => !s.isGraded).toList();
                  } else if (_selectedFilterIndex == 2) {
                    list = list.where((s) => s.isGraded).toList();
                  }

                  if (list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.assignment_turned_in_outlined, size: 48, color: AppColors.textTertiary),
                            const SizedBox(height: 12),
                            Text(
                              _selectedFilterIndex == 1
                                  ? 'Semua tugas telah dinilai!'
                                  : 'Belum ada pengumpulan tugas.',
                              style: AppTypography.h2.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Data pengumpulan tugas mahasiswa akan tampil secara realtime di sini.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenMargin,
                      vertical: 8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: list.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return _buildSubmissionCard(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmissionCard(SubmissionModel item) {
    final isGraded = item.isGraded;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(
          color: isGraded ? AppColors.primary.withAlpha(60) : AppColors.border,
          width: isGraded ? 1.2 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top: Student Avatar + Name + Status Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primarySubtle,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    item.studentName.isNotEmpty ? item.studentName[0] : 'M',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.primaryDark,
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
                      item.studentName,
                      style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NIM: ${item.studentNim.trim().isNotEmpty ? item.studentNim.trim() : 'NIM belum diisi'} • ${item.courseCode}',
                      style: AppTypography.bodySm.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: isGraded ? 'Nilai: ${item.gradeDisplay}' : 'Perlu Dinilai',
                variant: isGraded ? BadgeVariant.success : BadgeVariant.warning,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Course & Week Tag
          Text(
            item.weekLabel,
            style: AppTypography.labelMd.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          // Student note
          if (item.textContent != null && item.textContent!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: AppDimensions.roundedSm,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan Mahasiswa:',
                    style: AppTypography.labelSm.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.textContent!,
                    style: AppTypography.bodySm.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // File Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppDimensions.roundedSm,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded, size: 22, color: AppColors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.fileName,
                        style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.fileSize,
                        style: AppTypography.bodySm.copyWith(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      final url = await DatabaseService.instance.getSignedSubmissionUrl(item.fileUrl);
                      if (url == null) {
                        if (!mounted) return;
                        await showAppStatusPopup(
                          context: context,
                          title: 'Pratinjau Lokal',
                          message: 'Berkas "${item.fileName}" hanya tersedia untuk pratinjau lokal.',
                          type: AppStatusPopupType.info,
                        );
                        return;
                      }
                      final uri = Uri.parse(url);
                      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
                      if (!opened) {
                        if (!mounted) return;
                        await showAppStatusPopup(
                          context: context,
                          title: 'Gagal Membuka Berkas',
                          message: 'Tidak dapat membuka berkas ${item.fileName}.',
                          type: AppStatusPopupType.error,
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      await showAppStatusPopup(
                        context: context,
                        title: 'Gagal Mengunduh Berkas',
                        message: 'Gagal mengunduh berkas: $e',
                        type: AppStatusPopupType.error,
                      );
                    }
                  },
                  child: Text(
                    'Unduh',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lecturer Feedback Display (if already graded)
          if (isGraded && item.feedback != null && item.feedback!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: AppDimensions.roundedSm,
                border: Border.all(color: AppColors.primary.withAlpha(60)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.feedback_outlined, size: 14, color: AppColors.primaryDark),
                      const SizedBox(width: 6),
                      Text(
                        'Masukan Dosen (Skor: ${item.gradeDisplay}):',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.feedback!,
                    style: AppTypography.bodySm.copyWith(fontSize: 12, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Action Button to Grade / Edit Grade
          SizedBox(
            width: double.infinity,
            height: 38,
            child: isGraded
                ? OutlinedButton.icon(
                    onPressed: () => _openGradingModal(item),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primaryDark),
                    label: Text(
                      'Ubah Nilai & Masukan',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: () => _openGradingModal(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
                    ),
                    icon: const Icon(Icons.rate_review_rounded, size: 16, color: Colors.white),
                    label: Text(
                      'Beri Nilai Tugas',
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
