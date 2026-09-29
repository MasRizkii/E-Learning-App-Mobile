import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/theme/theme.dart';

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
  late final TextEditingController _deadlineContainer;

  bool _hasAssignment = false;
  String? _attachedFileName;
  String? _attachedFileSize;

  bool get _isEditing => widget.existingSyllabus != null;

  @override
  void initState() {
    super.initState();
    final syllabus = widget.existingSyllabus;
    _selectedWeek = syllabus?.weekNumber ?? 5;
    _titleController = TextEditingController(text: syllabus?.title ?? '');
    _descController = TextEditingController(text: syllabus?.description ?? '');
    _hasAssignment = syllabus?.status == SyllabusStatus.active;
    _deadlineContainer = TextEditingController(
      text: _hasAssignment ? '20 Sep 2026, 23:59 WIB' : '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _deadlineContainer.dispose();
    super.dispose();
  }

  void _simulatePickFile() {
    setState(() {
      _attachedFileName = 'Materi_Minggu_$_selectedWeek.pdf';
      _attachedFileSize = '2.8 MB';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berkas silabus materi berhasil dipilih (PDF).'),
      ),
    );
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final result = SyllabusModel(
      weekNumber: _selectedWeek,
      date: 'Okt 2026',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      status: _hasAssignment ? SyllabusStatus.active : SyllabusStatus.completed,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Materi minggu $_selectedWeek berhasil diperbarui!' : 'Materi minggu $_selectedWeek berhasil ditambahkan!',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Materi Mingguan' : 'Tambah Materi Mingguan',
          style: AppTypography.h2,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: AppDimensions.spaceMd),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Context Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school_rounded, size: 14, color: AppColors.primaryDark),
                    const SizedBox(width: 6),
                    Text(
                      '${widget.courseName} • ${widget.courseCode}',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Week Selector
              Text('Minggu Ke-', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedSm,
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedWeek,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                    items: List.generate(16, (i) => i + 1).map((week) {
                      return DropdownMenuItem<int>(
                        value: week,
                        child: Text('Minggu $week', style: AppTypography.bodyMd),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedWeek = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Title
              Text('Judul Materi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Eliminasi Gauss & Matriks Balikan',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul materi tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Description
              Text('Deskripsi & Silabus', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Tuliskan deskripsi topik, capaian pembelajaran, dan instruksi penugasan...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Deskripsi materi tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // File Dropzone Box (Lecturer attachment)
              Text('Lampiran Berkas Materi (PDF / PPT / DOCX)', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _simulatePickFile,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(
                      color: _attachedFileName != null ? AppColors.primary : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _attachedFileName != null ? AppColors.successBg : AppColors.primarySubtle,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _attachedFileName != null ? Icons.check_circle_outline_rounded : Icons.cloud_upload_outlined,
                          color: _attachedFileName != null ? AppColors.successText : AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _attachedFileName != null ? 'Berkas Materi Terpilih' : 'Unggah Silabus / Slide',
                        style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _attachedFileName != null ? '$_attachedFileName ($_attachedFileSize)' : 'Ketuk untuk memilih dokumen dari memori perangkat',
                        style: AppTypography.bodySm,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Toggle: Wajibkan Pengumpulan Tugas
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Wajibkan Pengumpulan Tugas',
                                style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Aktifkan portal dropzone pengumpulan berkas bagi mahasiswa di minggu ini.',
                                style: AppTypography.bodySm,
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _hasAssignment,
                          activeThumbColor: AppColors.primary,
                          activeTrackColor: AppColors.primarySubtle,
                          onChanged: (val) {
                            setState(() {
                              _hasAssignment = val;
                              if (val && _deadlineContainer.text.isEmpty) {
                                _deadlineContainer.text = '25 Okt 2026, 23:59 WIB';
                              }
                            });
                          },
                        ),
                      ],
                    ),

                    if (_hasAssignment) ...[
                      const Divider(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Batas Waktu Pengumpulan (Deadline)',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _deadlineContainer,
                        style: AppTypography.bodyMd,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: 25 Okt 2026, 23:59 WIB',
                          prefixIcon: Icon(Icons.timer_outlined, size: 20, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Submit Button
              ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedSm,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_rounded, size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      _isEditing ? 'Perbarui Materi' : 'Simpan & Publikasikan',
                      style: AppTypography.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.space3Xl),
            ],
          ),
        ),
      ),
    );
  }
}
