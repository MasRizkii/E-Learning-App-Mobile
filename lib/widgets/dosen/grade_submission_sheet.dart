import 'package:flutter/material.dart';
import '../../core/models/submission_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../common/status_popup.dart';

Future<void> showGradeSubmissionSheet({
  required BuildContext context,
  required SubmissionModel submission,
}) {
  final gradeController = TextEditingController(
    text: submission.grade != null ? submission.grade!.toStringAsFixed(0) : '',
  );
  final feedbackController = TextEditingController(
    text: submission.feedback ?? '',
  );
  final formKey = GlobalKey<FormState>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (modalContext, setModalState) {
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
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
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: const BoxDecoration(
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
                      Text(
                        'Nilai Tugas (Skala 0 - 100)',
                        style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: gradeController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTypography.h2.copyWith(fontSize: 22, color: AppColors.primaryDark),
                        decoration: InputDecoration(
                          hintText: 'Contoh: 85',
                          hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
                          prefixIcon: const Icon(Icons.grade_rounded, color: AppColors.primary),
                          suffixText: '/ 100',
                          suffixStyle: AppTypography.labelMd.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                          border: const OutlineInputBorder(
                            borderRadius: AppDimensions.roundedSm,
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: AppDimensions.roundedSm,
                            borderSide: BorderSide.none,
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
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedFull,
                            ),
                            onPressed: () => setModalState(() {
                              gradeController.text = score.toString();
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masukan & Catatan Dosen',
                        style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: feedbackController,
                        maxLines: 3,
                        style: AppTypography.bodyMd,
                        decoration: InputDecoration(
                          hintText: 'Tuliskan apresiasi, koreksi, atau saran perbaikan...',
                          hintStyle: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                          border: const OutlineInputBorder(
                            borderRadius: AppDimensions.roundedSm,
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: AppDimensions.roundedSm,
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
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
                                message:
                                    'Nilai untuk ${submission.studentName} berhasil disimpan secara realtime!',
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
                          icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                          label: Text(
                            'Simpan & Kirim Nilai',
                            style: AppTypography.labelLg.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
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
