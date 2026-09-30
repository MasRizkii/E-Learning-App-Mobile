import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/app_network_image.dart';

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
  late final TextEditingController _deadlineContainer;

  bool _hasAssignment = true;
  String? _attachedFileName;
  String? _attachedFileSize;
  DateTime _sessionDate = DateTime(2026, 9, 21);

  final List<String> _allowedFormats = ['PDF', 'DOCX', 'ZIP'];
  final Set<String> _selectedFormats = {'PDF', 'DOCX', 'ZIP'};

  bool get _isEditing => widget.existingSyllabus != null;

  @override
  void initState() {
    super.initState();
    final syllabus = widget.existingSyllabus;
    _selectedWeek = syllabus?.weekNumber ?? 3;
    _titleController = TextEditingController(
      text: syllabus?.title ?? (widget.existingSyllabus == null ? 'Sistem Persamaan Linier & Eliminasi Gauss' : ''),
    );
    _descController = TextEditingController(
      text: syllabus?.description ??
          'Materi minggu ini membahas penyelesaian sistem persamaan linier menggunakan eliminasi Gauss dan Gauss-Jordan. Mahasiswa diharapkan membaca modul bab 3 sebelum sesi laboratorium.',
    );
    _dateController = TextEditingController(text: '${_sessionDate.day} Sep ${_sessionDate.year}');
    _hasAssignment = syllabus != null ? (syllabus.status == SyllabusStatus.active) : true;
    _deadlineContainer = TextEditingController(
      text: '28 Sep 2026, 23:59 WIB',
    );

    // Initial dummy attachment if not editing
    if (!_isEditing) {
      _attachedFileName = 'Modul_Minggu_03_Eliminasi_Gauss.pdf';
      _attachedFileSize = '4.2 MB';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _dateController.dispose();
    _deadlineContainer.dispose();
    super.dispose();
  }

  void _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'ppt', 'pptx', 'docx', 'doc', 'zip', 'png', 'jpg'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Validasi batasan berkas 15MB sesuai PRD
        if (file.size > 15 * 1024 * 1024) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ukuran berkas melebihi batas maksimal 15MB.'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }

        final sizeInMb = (file.size / (1024 * 1024)).toStringAsFixed(1);
        setState(() {
          _attachedFileName = file.name;
          _attachedFileSize = '$sizeInMb MB';
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Berkas silabus "${file.name}" ($sizeInMb MB) berhasil dipilih.'),
            backgroundColor: const Color(0xFF10B981),
          ),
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

  void _handleSave({bool isDraft = false}) {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final description = _descController.text.trim().isNotEmpty
        ? _descController.text.trim()
        : 'Materi pembelajaran dan panduan silabus sesi minggu $_selectedWeek.';

    final result = SyllabusModel(
      weekNumber: _selectedWeek,
      date: _dateController.text.trim().isNotEmpty ? _dateController.text.trim() : 'Sep 2026',
      title: title,
      description: description,
      status: isDraft
          ? SyllabusStatus.locked
          : (_hasAssignment ? SyllabusStatus.active : SyllabusStatus.completed),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isDraft
              ? 'Materi minggu $_selectedWeek disimpan sebagai draf.'
              : (_isEditing
                  ? 'Materi minggu $_selectedWeek berhasil diperbarui!'
                  : 'Materi minggu $_selectedWeek berhasil dipublikasikan!'),
        ),
        backgroundColor: isDraft ? AppColors.textSecondary : const Color(0xFF10B981),
      ),
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = _attachedFileName?.toLowerCase().endsWith('.pdf') ?? false;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const AppLogo(size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _isEditing ? 'Edit Materi' : 'Tambah Materi',
                style: AppTypography.h2.copyWith(fontSize: 17),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.screenMargin),
            child: CircleAvatar(
              radius: 17,
              backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&auto=format&fit=crop&q=80'),
            ),
          ),
        ],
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
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppDimensions.spaceLg),

              // Assignment Section Card (Wajibkan Pengumpulan Tugas)
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.assignment_outlined, color: AppColors.primaryDark, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Wajibkan Pengumpulan Tugas',
                                  style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Mahasiswa mengunggah berkas solusi',
                                  style: AppTypography.bodySm.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Switch.adaptive(
                          value: _hasAssignment,
                          activeThumbColor: AppColors.primary,
                          activeTrackColor: AppColors.primarySubtle,
                          onChanged: (val) {
                            setState(() {
                              _hasAssignment = val;
                            });
                          },
                        ),
                      ],
                    ),

                    if (_hasAssignment) ...[
                      const Divider(height: 24),

                      // Deadline Field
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
                          hintText: 'Contoh: 28 Sep 2026, 23:59 WIB',
                          prefixIcon: Icon(Icons.schedule_rounded, size: 18, color: AppColors.textSecondary),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Format Berkas yang Diizinkan (Chips)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Format Berkas yang Diizinkan',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: _allowedFormats.map((fmt) {
                          final isSelected = _selectedFormats.contains(fmt);
                          return FilterChip(
                            label: Text(fmt),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedFormats.add(fmt);
                                } else {
                                  _selectedFormats.remove(fmt);
                                }
                              });
                            },
                            selectedColor: AppColors.primarySubtle,
                            checkmarkColor: AppColors.primaryDark,
                            labelStyle: AppTypography.labelSm.copyWith(
                              color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedFull,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),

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
