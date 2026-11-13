import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../common/status_popup.dart';

/// Shared enrollment bottom sheet that properly owns and disposes its
/// [TextEditingController] inside widget [State.dispose] so route dismissal
/// animations never touch a disposed controller.
Future<bool> showCourseEnrollBottomSheet({
  required BuildContext context,
  required String courseCode,
  required String courseTitle,
  required String lecturerName,
  required String sksLabel,
  required bool requiresKey,
  bool isProdiVariant = false,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _CourseEnrollBottomSheet(
      parentContext: context,
      courseCode: courseCode,
      courseTitle: courseTitle,
      lecturerName: lecturerName,
      sksLabel: sksLabel,
      requiresKey: requiresKey,
      isProdiVariant: isProdiVariant,
    ),
  );
  return result == true;
}

class _CourseEnrollBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final String courseCode;
  final String courseTitle;
  final String lecturerName;
  final String sksLabel;
  final bool requiresKey;
  final bool isProdiVariant;

  const _CourseEnrollBottomSheet({
    required this.parentContext,
    required this.courseCode,
    required this.courseTitle,
    required this.lecturerName,
    required this.sksLabel,
    required this.requiresKey,
    required this.isProdiVariant,
  });

  @override
  State<_CourseEnrollBottomSheet> createState() => _CourseEnrollBottomSheetState();
}

class _CourseEnrollBottomSheetState extends State<_CourseEnrollBottomSheet> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  String _formatEnrollError(Object error) {
    if (error is PostgrestException) {
      final msg = error.message.trim();
      if (msg.isNotEmpty) return msg;
    }
    final raw = error.toString().replaceFirst(RegExp(r'^(Bad state|Exception|StateError):\s*'), '').trim();
    return raw.isNotEmpty ? raw : 'Terjadi kendala saat memproses pendaftaran.';
  }

  Future<void> _submit() async {
    final key = _passwordController.text.trim();

    if (widget.requiresKey && key.isEmpty) {
      await showAppStatusPopup(
        context: context,
        title: 'Kunci Pendaftaran Diperlukan',
        message: 'Harap masukkan password pendaftaran kursus terlebih dahulu.',
        type: AppStatusPopupType.warning,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await DatabaseService.instance.enrollInCourse(
        courseCode: widget.courseCode,
        enrollmentKey: widget.requiresKey ? key : null,
      );
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
      if (!mounted) return;
      final detail = _formatEnrollError(e);
      final isWrongKey = detail.toLowerCase().contains('kunci pendaftaran salah') ||
          detail.toLowerCase().contains('kunci') && detail.toLowerCase().contains('salah');
      await showAppStatusPopup(
        context: context,
        title: isWrongKey
            ? 'Kunci Pendaftaran Salah'
            : (widget.isProdiVariant ? 'Pendaftaran Gagal' : 'Pendaftaran Ditolak'),
        message: isWrongKey
            ? 'Password / kunci pendaftaran yang Anda masukkan salah. Periksa kembali huruf besar/kecil atau hubungi dosen pengampu.'
            : detail,
        type: AppStatusPopupType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppDimensions.screenMargin,
          right: AppDimensions.screenMargin,
          top: AppDimensions.spaceLg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppDimensions.space2Xl,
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
                  color: widget.isProdiVariant ? AppColors.border : AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),
            if (widget.isProdiVariant) ...[
              Text('Pendaftaran Kursus Prodi', style: AppTypography.h2),
              const SizedBox(height: 4),
              Text(
                '${widget.courseTitle} • ${widget.courseCode}',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text('Dosen: ${widget.lecturerName} (${widget.sksLabel})', style: AppTypography.bodySm),
            ] else
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedSm,
                    ),
                    child: const Icon(Icons.key_rounded, color: AppColors.primaryDark, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pendaftaran Kursus',
                          style: AppTypography.h2.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.courseTitle} (${widget.courseCode})',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            SizedBox(height: widget.isProdiVariant ? AppDimensions.spaceMd : AppDimensions.spaceLg),
            Text(
              widget.isProdiVariant
                  ? (widget.requiresKey
                      ? 'Masukkan Password Pendaftaran (Enrollment Key) yang telah diberikan oleh Dosen Pengampu untuk menambahkan kursus ini ke jadwal kuliah Anda.'
                      : 'Mata kuliah ini tidak memerlukan kunci pendaftaran. Tekan Daftar Kursus untuk menambahkan ke rencana studi Anda.')
                  : 'Masukkan Password Kursus (Enrollment Key) yang telah diberikan oleh Dosen Pengampu untuk mengakses silabus dan tugas.',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.textSecondary,
                height: widget.isProdiVariant ? 1.45 : 1.5,
              ),
            ),
            if (widget.requiresKey) ...[
              const SizedBox(height: AppDimensions.spaceMd),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: widget.isProdiVariant ? 'Contoh: TIK2026' : 'Contoh: KUNCI2026',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscure = !_obscure);
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.space2Xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Navigator.of(context).pop(false);
                          },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedSm,
                      ),
                    ),
                    child: Text(
                      'Batal',
                      style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedSm,
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            widget.isProdiVariant ? 'Daftar Kursus' : 'Daftar Sekarang',
                            style: AppTypography.labelMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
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
