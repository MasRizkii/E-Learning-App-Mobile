import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/app_file_picker.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_popup.dart';

class CreateAssignmentScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final int initialWeek;
  final List<int> availableWeeks;

  const CreateAssignmentScreen({
    super.key,
    required this.courseName,
    required this.courseCode,
    this.initialWeek = 3,
    this.availableWeeks = const [],
  });

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late int _selectedWeek;
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _maxScoreController;
  late final TextEditingController _weightController;

  String _assignmentType = 'Individu'; // Individu, Kelompok
  DateTime _deadlineDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _deadlineTime = const TimeOfDay(hour: 23, minute: 59);

  final List<String> _availableFormats = ['PDF', 'DOCX', 'ZIP', 'XLSX', 'JPG/PNG'];
  final Set<String> _selectedFormats = {'PDF', 'DOCX'};

  String _maxFileSize = '15 MB';
  final List<String> _fileSizeOptions = ['5 MB', '10 MB', '15 MB', '25 MB', '50 MB'];

  String? _attachedFileName;
  String? _attachedFileSize;
  Uint8List? _attachedFileBytes;

  bool _allowLateSubmission = true;
  bool _sendRealtimeNotification = true;
  bool _isPublishing = false;

  @override
  void initState() {
    super.initState();
    _selectedWeek = widget.availableWeeks.contains(widget.initialWeek)
        ? widget.initialWeek
        : (widget.availableWeeks.isNotEmpty ? widget.availableWeeks.first : widget.initialWeek);
    _titleController = TextEditingController(
      text: 'Tugas Minggu $_selectedWeek: Studi Kasus & Penerapan Algoritma',
    );
    _descController = TextEditingController(
      text: 'Kerjakan soal studi kasus yang terdapat pada berkas lampiran. Tuliskan analisis metode, langkah perhitungan, dan kesimpulan ke dalam format laporan rapi.',
    );
    _maxScoreController = TextEditingController(text: '100');
    _weightController = TextEditingController(text: '15');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _maxScoreController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadlineDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadlineDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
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
      setState(() => _deadlineDate = picked);
    }
  }

  Future<void> _pickDeadlineTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _deadlineTime,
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
      setState(() => _deadlineTime = picked);
    }
  }

  Future<void> _pickAttachmentFile() async {
    try {
      final picked = await pickValidatedFile(
        allowedExtensions: const ['pdf', 'docx', 'doc', 'zip', 'xlsx', 'pptx'],
        maxBytes: 15 * 1024 * 1024,
        oversizedMessage: 'Ukuran berkas soal melebihi batas maksimal 15 MB.',
        unreadableMessage: 'Berkas soal tidak dapat dibaca. Silakan pilih ulang berkas.',
      );
      if (picked == null || !mounted) return;
      setState(() {
        _attachedFileName = picked.name;
        _attachedFileSize = picked.formattedSize;
        _attachedFileBytes = picked.bytes;
      });
      await showAppStatusPopup(
        context: context,
        title: 'Berkas Soal Terlampir',
        message: 'Berkas soal "$_attachedFileName" (${picked.formattedSize}) berhasil dipilih.',
        type: AppStatusPopupType.success,
      );
    } on AppFilePickException catch (e) {
      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: e.title,
        message: e.message,
        type: AppStatusPopupType.error,
      );
    } catch (e) {
      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Gagal Memilih Berkas',
        message: 'Gagal memilih berkas: $e',
        type: AppStatusPopupType.error,
      );
    }
  }

  void _handlePublish() async {
    if (!_formKey.currentState!.validate()) {
      await showAppStatusPopup(
        context: context,
        title: 'Kolom Wajib Belum Diisi',
        message: 'Lengkapi judul dan kolom wajib tugas sebelum menerbitkan.',
        type: AppStatusPopupType.warning,
      );
      return;
    }

    if (_selectedFormats.isEmpty) {
      await showAppStatusPopup(
        context: context,
        title: 'Format Pengumpulan Kosong',
        message: 'Pilih minimal 1 format berkas yang diizinkan untuk mahasiswa.',
        type: AppStatusPopupType.warning,
      );
      return;
    }

    setState(() => _isPublishing = true);

    String? uploadedUrl;
    if (_attachedFileBytes != null && _attachedFileName != null) {
      uploadedUrl = await DatabaseService.instance.uploadCourseMaterialFile(
        courseCode: widget.courseCode,
        weekNumber: _selectedWeek,
        fileBytes: _attachedFileBytes!,
        fileName: 'tugas_$_attachedFileName',
      );
    }

    final String dateStr =
        '${_deadlineDate.day.toString().padLeft(2, '0')}/${_deadlineDate.month.toString().padLeft(2, '0')}/${_deadlineDate.year}';
    final String timeStr =
        '${_deadlineTime.hour.toString().padLeft(2, '0')}:${_deadlineTime.minute.toString().padLeft(2, '0')} WIB';
    final String fullDeadline = '$dateStr, $timeStr';

    final assignmentData = {
      'weekNumber': _selectedWeek,
      'title': _titleController.text.trim(),
      'description': _descController.text.trim(),
      'deadline': fullDeadline,
      'maxScore': _maxScoreController.text.trim(),
      'weight': _weightController.text.trim(),
      'assignmentType': _assignmentType,
      'allowedFormats': _selectedFormats.toList(),
      'maxFileSize': _maxFileSize,
      'attachmentFile': _attachedFileName,
      'attachmentSize': _attachedFileSize,
      'attachmentUrl': uploadedUrl,
      'allowLate': _allowLateSubmission,
      'notifyStudents': _sendRealtimeNotification,
    };

    if (!mounted) return;
    setState(() => _isPublishing = false);

    Navigator.of(context).pop(assignmentData);
  }

  @override
  Widget build(BuildContext context) {
    final String dateFormatted =
        '${_deadlineDate.day} ${_monthName(_deadlineDate.month)} ${_deadlineDate.year}';
    final String timeFormatted =
        '${_deadlineTime.hour.toString().padLeft(2, '0')}:${_deadlineTime.minute.toString().padLeft(2, '0')} WIB';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'Tambah Tugas Baru',
        subtitle: '${widget.courseName} • ${widget.courseCode}',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(AppDimensions.screenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildSessionCard(),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildAssignmentInfoCard(),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildDeadlineCard(dateFormatted, timeFormatted),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildFormatCard(),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildAttachmentCard(),
                const SizedBox(height: AppDimensions.spaceLg),
                _buildSettingsCard(),
                const SizedBox(height: AppDimensions.space2Xl),
                _buildActionRow(),
                const SizedBox(height: AppDimensions.space4Xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.primary.withAlpha(60)),
      ),
      child: Row(
        children: [
          const AppLogo(size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Publikasi Tugas Mahasiswa UNWAHAS',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tugas yang dibuat akan langsung tampil di silabus mahasiswa dan terhubung ke sistem penilaian realtime.',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard() {
    return _buildSectionCard(
      title: 'Target Sesi & Sifat Tugas',
      icon: Icons.calendar_view_week_rounded,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pertemuan Kuliah *', style: AppTypography.labelMd),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppDimensions.roundedSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedWeek,
                        isExpanded: true,
                        items: widget.availableWeeks
                            .map((week) => DropdownMenuItem<int>(
                                  value: week,
                                  child: Text(
                                    'Minggu ke-$week',
                                    style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedWeek = val;
                              _titleController.text =
                                  'Tugas Minggu $_selectedWeek: Studi Kasus & Penerapan Algoritma';
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sifat Pengerjaan', style: AppTypography.labelMd),
                  const SizedBox(height: 6),
                  Row(
                    children: ['Individu', 'Kelompok'].map((type) {
                      final isSelected = _assignmentType == type;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.background,
                            labelStyle: AppTypography.labelSm.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 11,
                            ),
                            onSelected: (_) => setState(() => _assignmentType = type),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAssignmentInfoCard() {
    return _buildSectionCard(
      title: 'Informasi & Petunjuk Tugas',
      icon: Icons.assignment_outlined,
      children: [
        Text('Judul Tugas *', style: AppTypography.labelMd),
        const SizedBox(height: 6),
        TextFormField(
          controller: _titleController,
          style: AppTypography.bodyMd,
          decoration: const InputDecoration(
            hintText: 'Contoh: Tugas 03: Eliminasi Gauss & Gauss-Jordan',
            prefixIcon: Icon(Icons.title_rounded, color: AppColors.textSecondary, size: 20),
          ),
          validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Judul tugas tidak boleh kosong.' : null,
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Text('Deskripsi & Petunjuk Pengerjaan *', style: AppTypography.labelMd),
        const SizedBox(height: 6),
        TextFormField(
          controller: _descController,
          maxLines: 4,
          style: AppTypography.bodyMd,
          decoration: const InputDecoration(
            hintText: 'Tuliskan deskripsi soal, kriteria penilaian, dan instruksi pengumpulan...',
          ),
          validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Petunjuk tugas tidak boleh kosong.' : null,
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nilai Maksimal', style: AppTypography.labelMd),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _maxScoreController,
                    keyboardType: TextInputType.number,
                    style: AppTypography.bodyMd,
                    decoration: const InputDecoration(
                      suffixText: 'Poin',
                      prefixIcon: Icon(Icons.grade_rounded, color: AppColors.textSecondary, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bobot Nilai Akhir', style: AppTypography.labelMd),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    style: AppTypography.bodyMd,
                    decoration: const InputDecoration(
                      suffixText: '%',
                      prefixIcon: Icon(Icons.pie_chart_outline_rounded, color: AppColors.textSecondary, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeadlineCard(String dateFormatted, String timeFormatted) {
    Widget pickerTile({
      required IconData icon,
      required String label,
      required String value,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDimensions.roundedSm,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppDimensions.roundedSm,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppTypography.bodySm.copyWith(fontSize: 10)),
                      Text(value, style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildSectionCard(
      title: 'Batas Pengumpulan (Deadline)',
      icon: Icons.alarm_rounded,
      children: [
        Row(
          children: [
            pickerTile(
              icon: Icons.calendar_today_rounded,
              label: 'Tanggal Tenggat',
              value: dateFormatted,
              onTap: _pickDeadlineDate,
            ),
            const SizedBox(width: 12),
            pickerTile(
              icon: Icons.schedule_rounded,
              label: 'Jam Tenggat',
              value: timeFormatted,
              onTap: _pickDeadlineTime,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormatCard() {
    return _buildSectionCard(
      title: 'Format Berkas yang Diizinkan',
      icon: Icons.file_present_rounded,
      children: [
        Text(
          'Pilih format file yang diperbolehkan diunggah oleh mahasiswa:',
          style: AppTypography.bodySm,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _availableFormats.map((format) {
            final isSelected = _selectedFormats.contains(format);
            return FilterChip(
              label: Text(format),
              selected: isSelected,
              selectedColor: AppColors.primarySubtle,
              checkmarkColor: AppColors.primaryDark,
              labelStyle: AppTypography.labelSm.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedFormats.add(format);
                  } else if (_selectedFormats.length > 1) {
                    _selectedFormats.remove(format);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Batas Maksimal Ukuran File', style: AppTypography.labelMd),
            DropdownButton<String>(
              value: _maxFileSize,
              underline: const SizedBox(),
              items: _fileSizeOptions
                  .map((sz) => DropdownMenuItem<String>(
                        value: sz,
                        child: Text(sz, style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700)),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _maxFileSize = val);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttachmentCard() {
    return _buildSectionCard(
      title: 'Lampiran Berkas Soal (Opsional)',
      icon: Icons.attach_file_rounded,
      children: [
        Text(
          'Lampirkan dokumen panduan atau lembar soal (PDF/DOCX) agar mahasiswa dapat mengunduhnya langsung:',
          style: AppTypography.bodySm,
        ),
        const SizedBox(height: 12),
        if (_attachedFileName == null)
          OutlinedButton.icon(
            onPressed: _pickAttachmentFile,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary, width: 1.2),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedSm),
            ),
            icon: const Icon(Icons.cloud_upload_outlined, color: AppColors.primary),
            label: Text(
              'Pilih Dokumen Soal Tugas',
              style: AppTypography.labelMd.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppDimensions.roundedSm,
              border: Border.all(color: AppColors.primary.withAlpha(100)),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primary, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _attachedFileName!,
                        style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _attachedFileSize ?? 'PDF',
                        style: AppTypography.bodySm.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.error),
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
    );
  }

  Widget _buildSettingsCard() {
    return _buildSectionCard(
      title: 'Pengaturan Tambahan',
      icon: Icons.tune_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: _allowLateSubmission,
          activeTrackColor: AppColors.primary,
          title: Text(
            'Izinkan Pengumpulan Terlambat',
            style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Mahasiswa tetap dapat mengumpulkan setelah batas deadline dengan penanda "Terlambat".',
            style: AppTypography.bodySm.copyWith(fontSize: 11),
          ),
          onChanged: (val) => setState(() => _allowLateSubmission = val),
        ),
        const Divider(height: 16),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: _sendRealtimeNotification,
          activeTrackColor: AppColors.primary,
          title: Text(
            'Kirim Notifikasi Realtime ke Mahasiswa',
            style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Mengirimkan pemberitahuan otomatis ke aplikasi mahasiswa mengenai tugas baru ini.',
            style: AppTypography.bodySm.copyWith(fontSize: 11),
          ),
          onChanged: (val) => setState(() => _sendRealtimeNotification = val),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
            ),
            child: Text(
              'Batal',
              style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: ElevatedButton.icon(
            onPressed: _isPublishing ? null : _handlePublish,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 0,
              shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
            ),
            icon: _isPublishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.publish_rounded, size: 20, color: Colors.white),
            label: Text(
              _isPublishing ? 'Mempublikasikan...' : 'Publikasikan Tugas',
              style: AppTypography.labelMd.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: AppTypography.h2.copyWith(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppDimensions.spaceMd),
          ...children,
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return (month >= 1 && month <= 12) ? months[month] : '';
  }
}
