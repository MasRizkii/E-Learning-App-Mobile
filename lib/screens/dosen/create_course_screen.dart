import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/picked_file_bytes.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/status_popup.dart';

class CreateCourseScreen extends StatefulWidget {
  const CreateCourseScreen({super.key});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  final _prodiController = TextEditingController(text: 'TIK (Teknik Informatika)');
  final _codeController = TextEditingController(text: 'TIK2610W');
  final _titleController = TextEditingController(text: 'Metode Numerik');
  final _descController = TextEditingController(
    text: 'Mata kuliah ini membahas metode komputasi numerik untuk menyelesaikan masalah matematika terapan, integrasi numerik, dan persamaan diferensial.',
  );
  final _enrollmentKeyController = TextEditingController();

  int _selectedSks = 3;
  bool _obscureEnrollmentKey = false;
  String _selectedDay = 'Senin';
  final _scheduleTimeController = TextEditingController(text: '08:00 - 10:30 WIB');
  final _roomController = TextEditingController();

  Uint8List? _selectedBannerBytes;
  String? _selectedBannerFileName;
  String? _bannerError;
  bool _isSaving = false;

  @override
  void dispose() {
    _prodiController.dispose();
    _codeController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _enrollmentKeyController.dispose();
    _scheduleTimeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickHeaderPhoto() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final bytes = await readPickedFileBytes(file);
      if (bytes == null) {
        if (!mounted) return;
        const msg = 'Data foto header tidak terbaca. Silakan pilih ulang berkas PNG, JPG, atau JPEG.';
        setState(() => _bannerError = msg);
        await showAppStatusPopup(
          context: context,
          title: 'Foto Header Tidak Terbaca',
          message: msg,
          type: AppStatusPopupType.error,
        );
        return;
      }

      DatabaseService.validateCourseHeaderFile(bytes, file.name);
      if (!mounted) return;

      setState(() {
        _selectedBannerBytes = bytes;
        _selectedBannerFileName = file.name;
        _bannerError = null;
      });
    } on ArgumentError catch (e) {
      if (!mounted) return;
      final message = e.message?.toString() ?? 'Format foto header wajib PNG, JPG, atau JPEG.';
      setState(() => _bannerError = message);
      await showAppStatusPopup(
        context: context,
        title: 'Format Foto Tidak Sesuai',
        message: message,
        type: AppStatusPopupType.error,
      );
    } catch (e) {
      if (!mounted) return;
      final message = 'Gagal memilih foto header: $e';
      setState(() => _bannerError = message);
      await showAppStatusPopup(
        context: context,
        title: 'Gagal Memilih Foto',
        message: message,
        type: AppStatusPopupType.error,
      );
    }
  }

  List<String> _collectMissingRequiredFields() {
    final missing = <String>[];
    if (_roomController.text.trim().isEmpty) {
      missing.add('Ruangan Kelas');
    }
    if (_selectedBannerBytes == null || _selectedBannerFileName == null) {
      missing.add('Foto Header Kursus');
    }
    if (_prodiController.text.trim().isEmpty) {
      missing.add('Kode Program Studi');
    }
    if (_codeController.text.trim().length < 4) {
      missing.add('Kode Mata Kuliah (min. 4 karakter)');
    }
    if (_titleController.text.trim().isEmpty) {
      missing.add('Nama Mata Kuliah');
    }
    if (_scheduleTimeController.text.trim().isEmpty) {
      missing.add('Jam Perkuliahan');
    }
    return missing;
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final missing = _collectMissingRequiredFields();
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || missing.isNotEmpty) {
      if (_selectedBannerBytes == null || _selectedBannerFileName == null) {
        setState(
          () => _bannerError = 'Foto header kursus wajib diunggah (format PNG, JPG, atau JPEG).',
        );
      }
      final detail = missing.isNotEmpty
          ? 'Kolom berikut wajib diisi terlebih dahulu:\n• ${missing.join('\n• ')}'
          : 'Lengkapi seluruh kolom mata kuliah yang wajib diisi.';
      await showAppStatusPopup(
        context: context,
        title: 'Kolom Wajib Belum Diisi',
        message: detail,
        type: AppStatusPopupType.warning,
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _bannerError = null;
    });

    try {
      final headerUrl = await DatabaseService.instance.uploadCourseHeaderImage(
        courseCode: _codeController.text,
        fileBytes: _selectedBannerBytes!,
        fileName: _selectedBannerFileName!,
      );
      final profile = AuthService.instance.cachedProfile ?? await AuthService.instance.currentProfile();

      final newCourse = await DatabaseService.instance.createCourse(
        code: _codeController.text,
        title: _titleController.text,
        sks: _selectedSks,
        imageUrl: headerUrl,
        description: _descController.text,
        programStudi: _prodiController.text,
        scheduleDay: _selectedDay,
        scheduleTime: _scheduleTimeController.text.trim(),
        room: _roomController.text.trim(),
        requiresEnrollment: _enrollmentKeyController.text.trim().isNotEmpty,
        enrollmentKey: _enrollmentKeyController.text.trim(),
        lecturerName: profile?.namaLengkap,
      );

      if (!mounted) return;
      await showAppStatusPopup(
        context: context,
        title: 'Mata Kuliah Berhasil Dibuat',
        message: 'Mata kuliah "${newCourse.title}" (${newCourse.courseCode}) berhasil dibuat!',
        type: AppStatusPopupType.success,
      );

      if (!mounted) return;
      Navigator.of(context).pop(newCourse);
    } catch (e) {
      if (!mounted) return;
      final errStr = e.toString();
      final isDuplicateCode = errStr.toLowerCase().contains('sudah digunakan') ||
          errStr.toLowerCase().contains('duplicate') ||
          errStr.contains('23505');
      if (isDuplicateCode) {
        await showAppStatusPopup(
          context: context,
          title: 'Kode Mata Kuliah Sudah Digunakan',
          message:
              'Kode mata kuliah "${_codeController.text.trim().toUpperCase()}" sudah digunakan pada kursus lain. Silakan gunakan kode mata kuliah yang berbeda.',
          type: AppStatusPopupType.error,
        );
      } else {
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Membuat Kursus',
          message: 'Gagal membuat kursus: $e',
          type: AppStatusPopupType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'Buat Kursus Baru',
        subtitle: 'Kelola Mata Kuliah • UNWAHAS',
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
              // Subheader Context
              Row(
                children: [
                  const Icon(Icons.school_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Tambah Mata Kuliah • Buka Kelas Baru',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(hintText: 'Ruangan, mis. Lab Komputer 1', prefixIcon: Icon(Icons.meeting_room_outlined, size: 18)),
                validator: (value) => value == null || value.trim().isEmpty ? 'Ruangan wajib diisi' : null,
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Foto Header Kursus (Wajib PNG / JPG / JPEG)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Foto Header Kursus *', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    'Wajib PNG / JPG / JPEG',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: _isSaving ? null : _pickHeaderPhoto,
                borderRadius: AppDimensions.roundedMd,
                child: Container(
                  width: double.infinity,
                  height: 168,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(
                      color: _bannerError != null
                          ? AppColors.error
                          : (_selectedBannerBytes != null ? AppColors.primary : AppColors.border),
                      width: _bannerError != null || _selectedBannerBytes != null ? 1.5 : 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _selectedBannerBytes != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(_selectedBannerBytes!, fit: BoxFit.cover),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withAlpha(150),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 12,
                              right: 12,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedBannerFileName ?? 'header.png',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelSm.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(170),
                                      borderRadius: AppDimensions.roundedFull,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.photo_camera_outlined, size: 14, color: Colors.white),
                                        const SizedBox(width: 4),
                                        Text('Ganti Foto', style: AppTypography.labelSm.copyWith(color: Colors.white, fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.primarySubtle,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Pilih Foto Header (.PNG / .JPG / .JPEG)',
                              style: AppTypography.labelMd.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Maksimal 15 MB • Format gambar resmi mata kuliah',
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                ),
              ),
              if (_bannerError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _bannerError!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.error, fontSize: 12),
                ),
              ],

              const SizedBox(height: AppDimensions.spaceLg),

              // 1. Kode Program Studi
              Text('Kode Program Studi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _prodiController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: TIK (Teknik Informatika)',
                  prefixIcon: Icon(Icons.apartment_rounded, size: 20, color: AppColors.textSecondary),
                  fillColor: AppColors.background,
                  filled: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kode program studi wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 2. Kode Mata Kuliah
              Row(
                children: [
                  Text('Kode Mata Kuliah', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  const Text(' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: TIK2610W',
                  prefixIcon: Icon(Icons.tag_rounded, size: 20, color: AppColors.textSecondary),
                  fillColor: AppColors.background,
                  filled: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kode mata kuliah wajib diisi';
                  }
                  if (val.trim().length < 4) {
                    return 'Kode mata kuliah minimal 4 karakter';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 3. Nama Mata Kuliah
              Row(
                children: [
                  Text('Nama Mata Kuliah', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  const Text(' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Metode Numerik',
                  prefixIcon: Icon(Icons.menu_book_rounded, size: 20, color: AppColors.textSecondary),
                  fillColor: AppColors.background,
                  filled: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama mata kuliah tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 4. Jumlah Bobot SKS (Segmented Buttons)
              Text('Jumlah Bobot SKS', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [2, 3, 4].map((sks) {
                    final isSelected = _selectedSks == sks;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedSks = sks),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primarySubtle : Colors.transparent,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            '$sks SKS',
                            style: AppTypography.labelMd.copyWith(
                              color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              Text('Jadwal Perkuliahan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedDay,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today_outlined, size: 18)),
                      items: const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu']
                          .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                          .toList(),
                      onChanged: (day) => setState(() => _selectedDay = day ?? 'Senin'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _scheduleTimeController,
                      decoration: const InputDecoration(hintText: '08:00 - 10:30 WIB', prefixIcon: Icon(Icons.schedule_rounded, size: 18)),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Jam wajib diisi' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 5. Deskripsi Singkat Mata Kuliah
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Deskripsi Singkat Mata Kuliah', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    '${_descController.text.length}/300',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLength: 300,
                maxLines: 3,
                style: AppTypography.bodyMd,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Jelaskan capaian pembelajaran dan deskripsi silabus perkuliahan...',
                  counterText: '',
                  fillColor: AppColors.background,
                  filled: true,
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // 6. Kunci Pendaftaran (Enrollment Key)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Kunci Pendaftaran (Enrollment Key)', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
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
                controller: _enrollmentKeyController,
                obscureText: _obscureEnrollmentKey,
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Buat kunci pendaftaran mahasiswa',
                  prefixIcon: const Icon(Icons.key_rounded, size: 20, color: AppColors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureEnrollmentKey ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscureEnrollmentKey = !_obscureEnrollmentKey),
                  ),
                  fillColor: AppColors.background,
                  filled: true,
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Quick Preview Summary Card (matching Stitch)
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.verified_rounded, color: AppColors.primaryDark, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Penerbitan Instan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                          const SizedBox(height: 2),
                          Text(
                            'Mata kuliah otomatis terdaftar pada portal akademik mahasiswa prodi Anda setelah disimpan.',
                            style: AppTypography.bodySm.copyWith(color: AppColors.primaryDark, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20),
                label: Text(
                  _isSaving ? 'Mengunggah & Menyimpan...' : 'Simpan & Buat Kursus',
                  style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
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
