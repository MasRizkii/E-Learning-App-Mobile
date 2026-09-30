import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/status_badge.dart';

class MaterialDetailScreen extends StatefulWidget {
  final String courseTitle;
  final String courseCode;
  final String weekLabel;
  final String topicTitle;

  const MaterialDetailScreen({
    super.key,
    this.courseTitle = 'Metode Numerik',
    this.courseCode = 'TIK2610W',
    this.weekLabel = 'Minggu 2 • 14 Sep 2026',
    this.topicTitle = 'Akar Persamaan Non-Linear',
  });

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  final _notesController = TextEditingController();
  bool _isOriginalAgreed = false;
  String? _selectedFileName;
  String? _selectedFileSize;
  bool _isSubmitted = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'jpg', 'png'],
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final int maxBytes = 15 * 1024 * 1024; // Batas 15 MB

      if (file.size > maxBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Ukuran berkas melebihi batas maksimal 15 MB!'),
                ),
              ],
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }

      final sizeFormatted = file.size > 1024 * 1024
          ? '${(file.size / (1024 * 1024)).toStringAsFixed(2)} MB'
          : '${(file.size / 1024).toStringAsFixed(1)} KB';

      if (!mounted) return;
      setState(() {
        _selectedFileName = file.name;
        _selectedFileSize = sizeFormatted;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berkas "${file.name}" berhasil dipilih ($sizeFormatted).'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih berkas: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _clearFile() {
    setState(() {
      _selectedFileName = null;
      _selectedFileSize = null;
    });
  }

  void _handleSubmit() async {
    if (_selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih berkas tugas terlebih dahulu.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_isOriginalAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap centang pernyataan orisinalitas tugas.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmitted = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tugas berhasil dikumpulkan ke Supabase Storage!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${widget.courseTitle} • ${widget.courseCode}',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppDimensions.spaceMd),

            // Week Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    widget.weekLabel,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spaceMd),

            // Topic Title & Description
            Text(
              widget.topicTitle,
              style: AppTypography.headlineLg.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Silakan unduh lampiran soal di bawah ini. Kerjakan di kertas atau dokumen, jadikan berkas PDF, dan unggah pada kolom yang tersedia maksimal pukul 23:59 WIB.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppDimensions.spaceLg),

            // Deadline Banner Pill
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: AppDimensions.roundedMd,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.timer_outlined,
                      color: AppColors.warningText,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TENGGAT WAKTU',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.warningText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '20 Sep 2026, 23:59 WIB',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Section: Materi & Lembar Soal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.folder_open_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Materi & Lembar Soal',
                      style: AppTypography.h2.copyWith(fontSize: 18),
                    ),
                  ],
                ),
                Text(
                  '2 Berkas',
                  style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMd),

            // File Item 1
            _buildAttachmentItem(
              title: 'Tugas_01_Akar_Nonlinear.pdf',
              subtitle: '1.4 MB • Lembar Soal Tugas',
              icon: Icons.picture_as_pdf_rounded,
              iconBg: AppColors.errorBg,
              iconColor: AppColors.errorText,
              onDownload: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mengunduh Tugas_01_Akar_Nonlinear.pdf...')),
                );
              },
            ),

            const SizedBox(height: 10),

            // File Item 2
            _buildAttachmentItem(
              title: 'Modul_02_Biseksi_RegulaFalsi.pdf',
              subtitle: '3.2 MB • Slide Presentasi',
              icon: Icons.slideshow_rounded,
              iconBg: AppColors.primarySubtle,
              iconColor: AppColors.primaryDark,
              onDownload: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mengunduh Modul_02_Biseksi_RegulaFalsi.pdf...')),
                );
              },
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Section: Pengumpulan Tugas Card
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceXl),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengumpulan Tugas',
                              style: AppTypography.h2.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Format PDF / DOCX. Batas maksimal 15 MB.',
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isSubmitted
                          ? const StatusBadge(
                              label: 'Selesai',
                              variant: BadgeVariant.success,
                              showDot: true,
                            )
                          : const StatusBadge(
                              label: 'Belum Dikumpulkan',
                              variant: BadgeVariant.error,
                              showDot: true,
                            ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Textarea Field
                  Text(
                    'Catatan atau Jawaban Tambahan (Opsional)',
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppDimensions.roundedSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _notesController,
                      enabled: !_isSubmitted,
                      maxLines: 4,
                      style: AppTypography.bodyMd,
                      decoration: InputDecoration(
                        hintText: 'Tuliskan catatan atau jawaban di sini...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Dropzone / File Picker
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Berkas Tugas Mandiri',
                        style: AppTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Wajib diisi',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Dropzone Interactive Box
                  GestureDetector(
                    onTap: _isSubmitted ? null : _pickFile,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(
                          color: _selectedFileName != null ? AppColors.primary : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _selectedFileName != null ? AppColors.successBg : AppColors.primarySubtle,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _selectedFileName != null ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
                              size: 28,
                              color: _selectedFileName != null ? AppColors.successText : AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _selectedFileName != null ? 'Berkas Terpilih!' : 'Unggah Berkas',
                            style: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedFileName != null
                                ? 'Ketuk kembali untuk mengganti berkas'
                                : 'Ketuk untuk memilih file (PDF/DOCX, Maks 15MB)',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm,
                          ),

                          // File Preview Sub-card
                          if (_selectedFileName != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppDimensions.roundedSm,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(Icons.picture_as_pdf_rounded, size: 18, color: AppColors.primary),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '$_selectedFileName ($_selectedFileSize)',
                                            style: AppTypography.labelSm.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!_isSubmitted)
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                                      onPressed: _clearFile,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceMd),

                  // Honor Pledge Agreement
                  GestureDetector(
                    onTap: _isSubmitted
                        ? null
                        : () {
                            setState(() => _isOriginalAgreed = !_isOriginalAgreed);
                          },
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceSm),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppDimensions.roundedSm,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _isOriginalAgreed,
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            onChanged: _isSubmitted
                                ? null
                                : (val) {
                                    setState(() => _isOriginalAgreed = val ?? false);
                                  },
                          ),
                          Expanded(
                            child: Text(
                              'Saya menyatakan bahwa tugas ini adalah hasil karya orisinal mandiri.',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Submit CTA Button
                  ElevatedButton(
                    onPressed: (_isSubmitting || _isSubmitted) ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSubmitted ? AppColors.successText : AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedFull,
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isSubmitted ? Icons.task_alt_rounded : Icons.send_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isSubmitted ? 'Tugas Terkirim!' : 'Kirim Tugas',
                                style: AppTypography.labelLg.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space4Xl),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onDownload,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppDimensions.roundedSm,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.bodySm,
                ),
              ],
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.download_rounded, size: 20),
              color: AppColors.textPrimary,
              onPressed: onDownload,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
