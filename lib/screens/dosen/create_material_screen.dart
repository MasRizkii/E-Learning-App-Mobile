import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/picked_file_bytes.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_popup.dart';

class CreateMaterialScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final SyllabusModel? existingSyllabus;

  const CreateMaterialScreen({
    super.key,
    required this.courseName,
    required this.courseCode,
    this.existingSyllabus,
  });

  @override
  State<CreateMaterialScreen> createState() => _CreateMaterialScreenState();
}

class _CreateMaterialScreenState extends State<CreateMaterialScreen> {
  final _formKey = GlobalKey<FormState>();

  late int _selectedWeek;
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _dateController;
  String? _attachedFileName;
  String? _attachedFileSize;
  Uint8List? _attachedFileBytes;
  String? _existingAttachmentUrl;
  bool _isSaving = false;
  DateTime _sessionDate = DateTime(2026, 9, 21);


  bool get _isEditing => widget.existingSyllabus != null;

  @override
  void initState() {
    super.initState();
    final syllabus = widget.existingSyllabus;
    _selectedWeek = syllabus?.weekNumber ?? 1;
    _titleController = TextEditingController(
      text: syllabus?.title ?? '',
    );
    _descController = TextEditingController(
      text: syllabus?.description ?? '',
    );
    _dateController = TextEditingController(text: syllabus?.date ?? '');
    _attachedFileName = syllabus?.attachmentName;
    _attachedFileSize = syllabus?.attachmentSize;
    _existingAttachmentUrl = syllabus?.attachmentUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        withData: true,
        allowedExtensions: ['pdf', 'ppt', 'pptx', 'docx', 'doc', 'zip', 'png', 'jpg'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Validasi batasan berkas 15MB sesuai PRD
        if (file.size > 15 * 1024 * 1024) {
          if (!mounted) return;
          await showAppStatusPopup(
            context: context,
            title: 'Berkas Terlalu Besar',
            message: 'Ukuran berkas melebihi batas maksimal 15MB.',
            type: AppStatusPopupType.error,
          );
          return;
        }

        final bytes = await readPickedFileBytes(file);
        if (bytes == null) {
          if (!mounted) return;
          await showAppStatusPopup(
            context: context,
            title: 'Berkas Tidak Terbaca',
            message: 'Berkas silabus tidak dapat dibaca. Silakan pilih ulang berkas.',
            type: AppStatusPopupType.error,
          );
          return;
        }

        final sizeInMb = file.size > 1024 * 1024
            ? '${(file.size / (1024 * 1024)).toStringAsFixed(1)} MB'
            : '${(file.size / 1024).toStringAsFixed(0)} KB';
        setState(() {
          _attachedFileName = file.name;
          _attachedFileSize = sizeInMb;
          _attachedFileBytes = bytes;
        });

        if (!mounted) return;
        await showAppStatusPopup(
          context: context,
          title: 'Berkas Silabus Dipilih',
          message: 'Berkas "${file.name}" ($sizeInMb) siap diunggah.',
          type: AppStatusPopupType.success,
        );
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  void _selectSessionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sessionDate,
      firstDate: DateTime(2026, 8, 1),
      lastDate: DateTime(2027, 2, 28),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _sessionDate = picked;
        _dateController.text = '${picked.day} ${_getMonthName(picked.month)} ${picked.year}';
      });
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[(month - 1) % 12];
  }

  Future<void> _handleSave({bool isDraft = false}) async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) {
      await showAppStatusPopup(
        context: context,
        title: 'Kolom Wajib Belum Diisi',
        message: 'Judul materi wajib diisi terlebih dahulu sebelum menyimpan.',
        type: AppStatusPopupType.warning,
      );
      return;
    }

    setState(() => _isSaving = true);

    final title = _titleController.text.trim();
    final description = _descController.text.trim().isNotEmpty
        ? _descController.text.trim()
        : 'Materi pembelajaran dan panduan silabus sesi minggu $_selectedWeek.';

    String? uploadedUrl = _existingAttachmentUrl;
    if (_attachedFileBytes != null && _attachedFileName != null) {
      final url = await DatabaseService.instance.uploadCourseMaterialFile(
        courseCode: widget.courseCode,
        weekNumber: _selectedWeek,
        fileBytes: _attachedFileBytes!,
        fileName: _attachedFileName!,
      );
      if (url.isNotEmpty) {
        uploadedUrl = url;
      }
    } else if (_attachedFileName == null) {
      uploadedUrl = null;
    }

    final existing = widget.existingSyllabus;
    final result = SyllabusModel(
      weekNumber: _selectedWeek,
      date: _dateController.text.trim().isNotEmpty ? _dateController.text.trim() : 'Sep 2026',
      title: title,
      description: description,
      status: isDraft ? SyllabusStatus.locked : SyllabusStatus.active,
      hasAssignment: existing?.hasAssignment ?? false,
      deadline: existing?.deadline,
      attachmentName: _attachedFileName,
      attachmentSize: _attachedFileSize,
      attachmentUrl: uploadedUrl,
      assignmentTitle: existing?.assignmentTitle,
      assignmentDescription: existing?.assignmentDescription,
      assignmentFileName: existing?.assignmentFileName,
      assignmentFileSize: existing?.assignmentFileSize,
      assignmentFileUrl: existing?.assignmentFileUrl,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = _attachedFileName?.toLowerCase().endsWith('.pdf') ?? false;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: _isEditing ? 'Edit Materi' : 'Tambah Materi',
        subtitle: '${widget.courseName} • ${widget.courseCode}',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: AppDimensions.spaceMd),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Context Chip (matching Stitch Screen 2)
              Row(
                children: [
                  const Icon(Icons.menu_book_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${widget.courseName} (${widget.courseCode}) • Tambah Silabus & Sesi',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Status Mode Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mode Pengampu (Dosen)',
                              style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Semester Ganjil 2026/2027',
                              style: AppTypography.bodySm.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Text(
                        'Aktif',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.successText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 2-Column Row: Minggu Ke- & Tanggal Sesi
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Minggu Ke-
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Minggu Ke-', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                            const Text(' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppDimensions.roundedSm,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedWeek,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 20),
                              items: List.generate(16, (i) => i + 1).map((week) {
                                return DropdownMenuItem<int>(
                                  value: week,
                                  child: Row(
                                    children: [
                                      const Icon(Icons.tag_rounded, size: 16, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Text('$week', style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedWeek = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Tanggal Sesi
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Tanggal Sesi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                            const Text(' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _selectSessionDate,
                          borderRadius: AppDimensions.roundedSm,
                          child: IgnorePointer(
                            child: TextFormField(
                              controller: _dateController,
                              style: AppTypography.bodyMd,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.textSecondary),
                                fillColor: AppColors.background,
                                filled: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Judul Materi Perkuliahan
              Row(
                children: [
                  Text('Judul Materi Perkuliahan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  const Text(' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Sistem Persamaan Linier & Eliminasi Gauss',
                  prefixIcon: Icon(Icons.topic_outlined, size: 20, color: AppColors.textSecondary),
                  fillColor: AppColors.background,
                  filled: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul materi wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Deskripsi & Silabus (Opsional)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Deskripsi / Instruksi Pembelajaran', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSunken,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Text('Opsional', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 10)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Tuliskan deskripsi materi, panduan bacaan, atau instruksi praktikum untuk mahasiswa...',
                  fillColor: AppColors.background,
                  filled: true,
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Lampiran Berkas Materi (Dropzone & Selection Card)
              Text('Lampiran Berkas Materi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickFile,
                borderRadius: AppDimensions.roundedMd,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_upload_outlined,
                          color: AppColors.primaryDark,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Unggah Lampiran Silabus / Materi Perkuliahan',
                        style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Format PDF, PPTX, atau ZIP (Maksimal 15MB)',
                        style: AppTypography.bodySm.copyWith(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _pickFile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.textPrimary,
                          elevation: 0,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppDimensions.roundedFull,
                          ),
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppColors.primary),
                        label: Text(
                          'Pilih dari Perangkat',
                          style: AppTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Selected Attachment Preview Card (matching Stitch)
              if (_attachedFileName != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppDimensions.roundedSm,
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isPdf ? AppColors.errorBg : AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedSm,
                        ),
                        child: Icon(
                          isPdf ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
                          color: isPdf ? AppColors.errorText : AppColors.primaryDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _attachedFileName!,
                              style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${_attachedFileSize ?? '4.2 MB'} • Siap diunggah',
                              style: AppTypography.bodySm.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                        tooltip: 'Hapus berkas',
                        onPressed: () {
                          setState(() {
                            _attachedFileName = null;
                            _attachedFileSize = null;
                            _attachedFileBytes = null;
                            _existingAttachmentUrl = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppDimensions.spaceLg),

              const SizedBox(height: AppDimensions.space2Xl),

              // Primary Action: Publikasikan Materi
              ElevatedButton.icon(
                onPressed: () => _handleSave(isDraft: false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                  ),
                ),
                icon: const Icon(Icons.publish_rounded, color: Colors.white, size: 20),
                label: Text(
                  'Publikasikan Materi',
                  style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),

              const SizedBox(height: 8),

              // Secondary Action: Simpan Sebagai Draf
              TextButton(
                onPressed: () => _handleSave(isDraft: true),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(42),
                ),
                child: Text(
                  'Simpan Sebagai Draf',
                  style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
