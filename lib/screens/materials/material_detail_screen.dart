import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_material_model.dart';
import '../../core/models/submission_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_badge.dart';

class _AttachmentFileItem {
  final String title;
  final String subtitle;
  final String? url;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _AttachmentFileItem({
    required this.title,
    required this.subtitle,
    this.url,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });
}

class MaterialDetailScreen extends StatefulWidget {
  final String courseTitle;
  final String courseCode;
  final String weekLabel;
  final String topicTitle;
  final int? weekNumber;
  final bool initialSubmitted;
  final bool isLecturerPreview;

  const MaterialDetailScreen({
    super.key,
    this.courseTitle = 'Metode Numerik',
    this.courseCode = 'TIK2610W',
    this.weekLabel = 'Minggu 2 • 14 Sep 2026',
    this.topicTitle = 'Akar Persamaan Non-Linear',
    this.weekNumber,
    this.initialSubmitted = false,
    this.isLecturerPreview = false,
  });

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  final _notesController = TextEditingController();
  bool _isOriginalAgreed = false;
  String? _selectedFileName;
  String? _selectedFileSize;
  Uint8List? _selectedFileBytes;
  bool _isSubmitted = false;
  bool _isSubmitting = false;
  StreamSubscription<dynamic>? _materialsSubscription;

  int get _resolvedWeekNumber {
    if (widget.weekNumber != null && widget.weekNumber! > 0) {
      return widget.weekNumber!;
    }
    final match = RegExp(r'Minggu\s+(\d+)', caseSensitive: false).firstMatch(widget.weekLabel);
    return match != null ? (int.tryParse(match.group(1) ?? '') ?? 1) : 1;
  }

  String get _effectiveMaterialId =>
      '${widget.courseCode.trim().toUpperCase()}_week_$_resolvedWeekNumber';

  CourseMaterialModel? get _storedMaterial =>
      DatabaseService.instance.getCourseMaterial(widget.courseCode, _resolvedWeekNumber);

  bool get _isLecturerView =>
      widget.isLecturerPreview || (AuthService.instance.cachedProfile?.isDosen ?? false);

  bool get _hasAssignment {
    final stored = _storedMaterial;
    if (stored != null) {
      return stored.hasAssignment;
    }
    if (SupabaseConfig.client != null) {
      return false;
    }
    return true;
  }

  String get _cleanTopicTitle {
    final raw = (SupabaseConfig.client != null &&
            _storedMaterial != null &&
            _storedMaterial!.title.trim().isNotEmpty)
        ? _storedMaterial!.title
        : widget.topicTitle;
    return raw.replaceAll(' (Ada Tugas)', '').trim();
  }

  @override
  void initState() {
    super.initState();
    if (SupabaseConfig.client != null) {
      DatabaseService.instance.refreshMaterials();
    }
    _materialsSubscription = DatabaseService.instance.materialsStream.listen((_) {
      if (mounted) setState(() {});
    });
    final bool alreadySubmitted = widget.initialSubmitted ||
        DatabaseService.instance.isAssignmentSubmitted(
          courseCode: widget.courseCode,
          topicTitle: widget.topicTitle,
          weekLabel: widget.weekLabel,
          materialId: _effectiveMaterialId,
        );

    _isSubmitted = alreadySubmitted;
    if (_isSubmitted) {
      final existing = DatabaseService.instance.getSubmissionFor(
        courseCode: widget.courseCode,
        topicTitle: widget.topicTitle,
        materialId: _effectiveMaterialId,
        weekNumber: _resolvedWeekNumber,
      );
      _selectedFileName = existing?.fileName ?? 'Laporan_Tugas_${widget.courseCode}.pdf';
      _selectedFileSize = existing?.fileSize ?? '2.8 MB';
      _notesController.text = existing?.textContent ??
          'Saya telah menyelesaikan implementasi tugas dan mengunggah berkas laporan ke sistem akademik kampus.';
      _isOriginalAgreed = true;
    }
  }

  @override
  void didUpdateWidget(covariant MaterialDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSubmitted) {
      final bool alreadySubmitted = widget.initialSubmitted ||
          DatabaseService.instance.isAssignmentSubmitted(
            courseCode: widget.courseCode,
            topicTitle: widget.topicTitle,
            weekLabel: widget.weekLabel,
            materialId: _effectiveMaterialId,
          );
      if (alreadySubmitted) {
        final existing = DatabaseService.instance.getSubmissionFor(
          courseCode: widget.courseCode,
          topicTitle: widget.topicTitle,
          materialId: _effectiveMaterialId,
          weekNumber: _resolvedWeekNumber,
        );
        setState(() {
          _isSubmitted = true;
          _selectedFileName = existing?.fileName ?? 'Laporan_Tugas_${widget.courseCode}.pdf';
          _selectedFileSize = existing?.fileSize ?? '2.8 MB';
          _notesController.text = existing?.textContent ??
              'Saya telah menyelesaikan implementasi tugas dan mengunggah berkas laporan ke sistem akademik kampus.';
          _isOriginalAgreed = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _materialsSubscription?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  String get _topicDescription {
    final stored = _storedMaterial;
    if (SupabaseConfig.client != null && stored != null && stored.description.trim().isNotEmpty) {
      return stored.description;
    }
    final code = widget.courseCode.trim().toUpperCase();
    if (code == 'TIK3102W') {
      return 'Pelajari konsep $_cleanTopicTitle pada perkuliahan ${widget.courseTitle}. Unduh dataset training dan lembar soal tugas, lalu implementasikan algoritma serta evaluasi confusion matrix dalam format PDF/Notebook.';
    } else if (code == 'DKV1204W') {
      return 'Selesaikan studi kasus desain $_cleanTopicTitle. Unduh brief materi serta komponen antarmuka, buat prototipe interaktif di Figma, dan unggah laporan hasil analisis pengujian pengguna.';
    } else if (code == 'RPL2401W') {
      return 'Pelajari spesifikasi kebutuhan perangkat lunak pada materi $_cleanTopicTitle. Kerjakan backlog user story serta pemodelan sistem UML, lalu kumpulkan berkas laporan dokumen teknis.';
    } else if (code == 'TIK3201') {
      return 'Pelajari analisis kerentanan dan pengamanan jaringan pada modul $_cleanTopicTitle. Selesaikan skenario pengujian penetrasi dan laporkan hasil temuan serta mitigasi keamanan dalam berkas PDF.';
    } else if (stored != null && stored.description.trim().isNotEmpty) {
      return stored.description;
    } else {
      return 'Materi pembelajaran $_cleanTopicTitle untuk mata kuliah ${widget.courseTitle}.';
    }
  }

  List<_AttachmentFileItem> get _attachments {
    final stored = _storedMaterial;
    final hasUploadedFiles = ((stored?.attachmentName?.trim().isNotEmpty ?? false) ||
        (stored?.assignmentFileName?.trim().isNotEmpty ?? false));
    if (hasUploadedFiles || SupabaseConfig.client != null) {
      final items = <_AttachmentFileItem>[];
      final matFile = stored?.attachmentName?.trim();
      if (matFile != null && matFile.isNotEmpty) {
        final isPdf = matFile.toLowerCase().endsWith('.pdf');
        final size = (stored?.attachmentSize?.trim().isNotEmpty ?? false)
            ? stored!.attachmentSize!
            : 'Berkas';
        items.add(
          _AttachmentFileItem(
            title: matFile,
            subtitle: '$size • Materi Perkuliahan',
            url: stored?.attachmentUrl,
            icon: isPdf ? Icons.picture_as_pdf_rounded : Icons.slideshow_rounded,
            iconBg: isPdf ? AppColors.errorBg : AppColors.primarySubtle,
            iconColor: isPdf ? AppColors.errorText : AppColors.primaryDark,
          ),
        );
      }
      final assignFile = stored?.assignmentFileName?.trim();
      if (assignFile != null && assignFile.isNotEmpty) {
        final size = (stored?.assignmentFileSize?.trim().isNotEmpty ?? false)
            ? stored!.assignmentFileSize!
            : 'Berkas';
        items.add(
          _AttachmentFileItem(
            title: assignFile,
            subtitle: '$size • Lembar Soal Tugas',
            url: stored?.assignmentFileUrl,
            icon: Icons.assignment_outlined,
            iconBg: AppColors.warningBg,
            iconColor: AppColors.warningText,
          ),
        );
      }
      return items;
    }

    // Offline demo / widget test fallback when no stored material & no Supabase client
    final code = widget.courseCode.trim().toUpperCase();
    final cleanTopic = _cleanTopicTitle.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    return [
      _AttachmentFileItem(
        title: 'Tugas_${code}_$cleanTopic.pdf',
        subtitle: '1.4 MB • Lembar Soal Tugas',
        icon: Icons.picture_as_pdf_rounded,
        iconBg: AppColors.errorBg,
        iconColor: AppColors.errorText,
      ),
      _AttachmentFileItem(
        title: 'Slide_Materi_${code}_$cleanTopic.pdf',
        subtitle: '3.2 MB • Slide Presentasi Kuliah',
        icon: Icons.slideshow_rounded,
        iconBg: AppColors.primarySubtle,
        iconColor: AppColors.primaryDark,
      ),
    ];
  }

  String get _allowedFormatsDisplay {
    final raw = _storedMaterial?.assignmentAllowedFormats?.trim() ?? '';
    if (raw.isEmpty) return 'PDF / DOCX';
    return raw.replaceAll(', ', ' / ');
  }

  String get _maxSizeDisplay {
    final raw = _storedMaterial?.assignmentMaxSize?.trim() ?? '';
    if (raw.isEmpty) return '15 MB';
    return raw;
  }

  int get _maxAllowedBytes {
    final raw = _maxSizeDisplay.toUpperCase();
    final match = RegExp(r'(\d+)').firstMatch(raw);
    final mb = match != null ? (int.tryParse(match.group(1)!) ?? 15) : 15;
    return mb * 1024 * 1024;
  }

  Set<String> get _allowedExtensions {
    final raw = (_storedMaterial?.assignmentAllowedFormats ?? '').trim().toUpperCase();
    if (raw.isEmpty) {
      return {'pdf', 'docx', 'doc'};
    }
    final exts = <String>{};
    if (raw.contains('PDF')) exts.add('pdf');
    if (raw.contains('DOCX') || raw.contains('DOC')) {
      exts.addAll(['docx', 'doc']);
    }
    if (raw.contains('ZIP') || raw.contains('RAR')) {
      exts.addAll(['zip', 'rar']);
    }
    if (raw.contains('PPTX') || raw.contains('PPT')) {
      exts.addAll(['pptx', 'ppt']);
    }
    if (raw.contains('XLSX') || raw.contains('XLS')) {
      exts.addAll(['xlsx', 'xls']);
    }
    if (raw.contains('PY') || raw.contains('IPYNB')) {
      exts.addAll(['py', 'ipynb']);
    }
    if (raw.contains('JPG') || raw.contains('JPEG') || raw.contains('PNG')) {
      exts.addAll(['jpg', 'jpeg', 'png']);
    }
    return exts.isEmpty ? {'pdf', 'docx', 'doc'} : exts;
  }

  Future<void> _showCenterValidationDialog(String message, {String? detail}) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
        title: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Peringatan Berkas',
                style: AppTypography.h2.copyWith(fontSize: 16, color: AppColors.error),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: AppTypography.labelLg.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (detail != null && detail.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                detail,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final fileName = file.name.trim();
      final dotIdx = fileName.lastIndexOf('.');
      final ext = dotIdx >= 0 ? fileName.substring(dotIdx + 1).toLowerCase() : '';
      final allowed = _allowedExtensions;

      if (ext.isEmpty || !allowed.contains(ext)) {
        await _showCenterValidationDialog(
          'Format File yang anda kumpulkan tidak sesuai!',
          detail: 'Format yang diizinkan: $_allowedFormatsDisplay.',
        );
        return;
      }

      final int maxBytes = _maxAllowedBytes;
      final int actualBytes = file.bytes?.length ?? file.size;

      if (actualBytes > maxBytes) {
        await _showCenterValidationDialog(
          'File yang anda kumpulkan melebihi batas maksimal!',
          detail: 'Batas ukuran berkas maksimal adalah $_maxSizeDisplay.',
        );
        return;
      }

      final sizeFormatted = actualBytes > 1024 * 1024
          ? '${(actualBytes / (1024 * 1024)).toStringAsFixed(2)} MB'
          : '${(actualBytes / 1024).toStringAsFixed(1)} KB';

      if (!mounted) return;
      setState(() {
        _selectedFileName = file.name;
        _selectedFileSize = sizeFormatted;
        _selectedFileBytes = file.bytes;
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
      _selectedFileBytes = null;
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

    final profile = await AuthService.instance.currentProfile();
    if (profile == null && SupabaseConfig.client != null) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi Anda berakhir. Silakan masuk kembali.'), backgroundColor: AppColors.error),
      );
      return;
    }

    // The backend binds the row to the active user ID and stores real uploaded file bytes.
    final newSub = SubmissionModel(
      id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
      materialId: _effectiveMaterialId,
      studentId: profile?.id ?? 'local_demo_student',
      userId: profile?.id,
      studentName: (profile?.namaLengkap.isNotEmpty ?? false) ? profile!.namaLengkap : 'Mahasiswa UNWAHAS',
      studentNim: profile?.identifierId ?? '',
      textContent: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      fileUrl: 'local:${_selectedFileName ?? "Tugas_Mandiri.pdf"}',
      fileName: _selectedFileName ?? 'Tugas_Mandiri.pdf',
      fileSize: _selectedFileSize ?? '2.4 MB',
      courseCode: widget.courseCode,
      courseTitle: widget.courseTitle,
      weekLabel: '${widget.weekLabel} • ${widget.topicTitle}',
      createdAt: DateTime.now(),
    );
    try {
      await DatabaseService.instance.submitAssignment(
        newSub,
        fileBytes: _selectedFileBytes,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tugas belum tersimpan di server: $error'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmitted = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text('Tugas berhasil di upload'),
            ),
          ],
        ),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        title: widget.courseTitle,
        subtitle: '${widget.courseCode} • Universitas Wahid Hasyim',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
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
              _cleanTopicTitle,
              style: AppTypography.headlineLg.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _topicDescription,
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),

            if (_hasAssignment) ...[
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
                    Expanded(
                      child: Column(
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
                            (_storedMaterial?.deadline?.trim().isNotEmpty ?? false)
                                ? _storedMaterial!.deadline!
                                : '20 Sep 2026, 23:59 WIB',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if ((_storedMaterial?.assignmentTitle?.trim().isNotEmpty ?? false) ||
                  (_storedMaterial?.assignmentDescription?.trim().isNotEmpty ?? false)) ...[
                const SizedBox(height: AppDimensions.spaceMd),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_storedMaterial?.assignmentTitle?.trim().isNotEmpty ?? false) ...[
                        Text(
                          _storedMaterial!.assignmentTitle!,
                          style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (_storedMaterial?.assignmentDescription?.trim().isNotEmpty ?? false)
                        Text(
                          _storedMaterial!.assignmentDescription!,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.5),
                        ),
                    ],
                  ),
                ),
              ],
            ],

            const SizedBox(height: AppDimensions.space2Xl),

            // Section: Materi & Lembar Soal
            Builder(builder: (context) {
              final attachments = _attachments;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.folder_open_rounded, color: AppColors.primary, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            _hasAssignment ? 'Materi & Lembar Soal' : 'Berkas Materi Perkuliahan',
                            style: AppTypography.h2.copyWith(fontSize: 18),
                          ),
                        ],
                      ),
                      Text(
                        '${attachments.length} Berkas',
                        style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  if (attachments.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Belum ada berkas lampiran yang diunggah dosen untuk sesi ini.',
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (int i = 0; i < attachments.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _buildAttachmentItem(
                        title: attachments[i].title,
                        subtitle: attachments[i].subtitle,
                        icon: attachments[i].icon,
                        iconBg: attachments[i].iconBg,
                        iconColor: attachments[i].iconColor,
                        onDownload: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Mengunduh ${attachments[i].title}...')),
                          );
                        },
                      ),
                    ],
                ],
              );
            }),

            const SizedBox(height: AppDimensions.space2Xl),

            if (_isLecturerView)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle.withAlpha(110),
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.primary.withAlpha(80)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.visibility_rounded, size: 18, color: AppColors.primaryDark),
                            const SizedBox(width: 8),
                            Text(
                              'Pratinjau Detail Materi (Dosen)',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        _hasAssignment
                            ? const StatusBadge(label: 'Ada Tugas', variant: BadgeVariant.warning)
                            : const StatusBadge(label: 'Materi Kuliah', variant: BadgeVariant.primary),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _hasAssignment
                          ? 'Pertemuan ini memiliki tugas aktif. Mahasiswa dapat mengunduh berkas di atas dan mengumpulkan tugas sebelum tenggat waktu.'
                          : 'Pertemuan ini hanya berisi materi perkuliahan tanpa penugasan. Mahasiswa tidak diminta mengumpulkan berkas tugas.',
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.45),
                    ),
                    if (_hasAssignment) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.dosenSubmissions,
                              arguments: {
                                'courseName': widget.courseTitle,
                                'courseCode': widget.courseCode,
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            minimumSize: const Size(0, 42),
                            shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
                          ),
                          icon: const Icon(Icons.rate_review_outlined, size: 18, color: Colors.white),
                          label: Text(
                            'Periksa Pengumpulan Tugas',
                            style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else if (!_hasAssignment)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySubtle,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.menu_book_rounded, color: AppColors.primaryDark, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Materi Perkuliahan (Tanpa Tugas)',
                            style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dosen tidak menambahkan tugas pada pertemuan ini. Silakan pelajari deskripsi dan unduh berkas materi yang tersedia di atas.',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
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
                              'Format $_allowedFormatsDisplay. Batas maksimal $_maxSizeDisplay.',
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isSubmitted
                          ? const StatusBadge(
                              label: 'Tugas sudah dikumpulkan',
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

                  // Notes Banner if already submitted
                  if (_isSubmitted) ...[
                    const SizedBox(height: AppDimensions.spaceMd),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: AppDimensions.roundedSm,
                        border: Border.all(color: const Color(0xFF10B981).withAlpha(120)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tugas sudah dikumpulkan',
                                  style: AppTypography.labelMd.copyWith(
                                    color: const Color(0xFF065F46),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Form pengisian tugas tidak dapat diisi lagi karena Anda telah berhasil mengajukan tugas ini ke sistem.',
                                  style: AppTypography.bodySm.copyWith(
                                    color: const Color(0xFF047857),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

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
                      color: _isSubmitted ? const Color(0xFFF8FAFC) : AppColors.background,
                      borderRadius: AppDimensions.roundedSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _notesController,
                      enabled: !_isSubmitted,
                      maxLines: 4,
                      style: AppTypography.bodyMd.copyWith(
                        color: _isSubmitted ? AppColors.textSecondary : AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: _isSubmitted
                            ? 'Tugas telah diajukan (Form dikunci)'
                            : 'Tuliskan catatan atau jawaban di sini...',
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
                        _isSubmitted ? 'Terkunci' : 'Wajib diisi',
                        style: AppTypography.labelSm.copyWith(
                          color: _isSubmitted ? AppColors.textSecondary : AppColors.primary,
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
                        color: _isSubmitted ? const Color(0xFFF8FAFC) : AppColors.background,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(
                          color: _selectedFileName != null
                              ? (_isSubmitted ? const Color(0xFF10B981) : AppColors.primary)
                              : AppColors.border,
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
                            _isSubmitted
                                ? 'Berkas Telah Diunggah'
                                : (_selectedFileName != null ? 'Berkas Terpilih!' : 'Unggah Berkas'),
                            style: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isSubmitted
                                ? 'Berkas tugas terkunci karena sudah diajukan'
                                : (_selectedFileName != null
                                    ? 'Ketuk kembali untuk mengganti berkas'
                                    : 'Ketuk untuk memilih file (PDF/DOCX, Maks 15MB)'),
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
                        color: _isSubmitted ? const Color(0xFFF8FAFC) : AppColors.background,
                        borderRadius: AppDimensions.roundedSm,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _isOriginalAgreed,
                            activeColor: _isSubmitted ? const Color(0xFF10B981) : AppColors.primary,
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
                                color: _isSubmitted ? AppColors.textSecondary : AppColors.textPrimary,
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
                      backgroundColor: _isSubmitted ? const Color(0xFFE2E8F0) : AppColors.primary,
                      foregroundColor: _isSubmitted ? const Color(0xFF065F46) : Colors.white,
                      disabledBackgroundColor: const Color(0xFFF1F5F9),
                      disabledForegroundColor: const Color(0xFF047857),
                      shape: const RoundedRectangleBorder(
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
                                _isSubmitted ? Icons.check_circle_rounded : Icons.send_rounded,
                                size: 18,
                                color: _isSubmitted ? const Color(0xFF10B981) : Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isSubmitted ? 'Tugas sudah dikumpulkan' : 'Kirim Tugas',
                                style: AppTypography.labelLg.copyWith(
                                  color: _isSubmitted ? const Color(0xFF047857) : Colors.white,
                                  fontWeight: FontWeight.w700,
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
