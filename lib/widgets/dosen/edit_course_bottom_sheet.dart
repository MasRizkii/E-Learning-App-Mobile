import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/app_file_picker.dart';
import '../common/app_network_image.dart';
import '../common/status_popup.dart';

class EditedCourseResult {
  final String title;
  final String description;
  final String imageUrl;
  final String day;
  final String time;
  final String room;

  const EditedCourseResult({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.day,
    required this.time,
    required this.room,
  });
}

class EditCourseBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final String courseCode;
  final String initialTitle;
  final String initialDescription;
  final String initialImageUrl;
  final String initialDay;
  final String initialTime;
  final String initialRoom;

  const EditCourseBottomSheet({
    super.key,
    required this.parentContext,
    required this.courseCode,
    required this.initialTitle,
    required this.initialDescription,
    required this.initialImageUrl,
    required this.initialDay,
    required this.initialTime,
    required this.initialRoom,
  });

  @override
  State<EditCourseBottomSheet> createState() => _EditCourseBottomSheetState();
}

class _EditCourseBottomSheetState extends State<EditCourseBottomSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _timeController;
  late final TextEditingController _roomController;
  late final TextEditingController _enrollmentKeyController;
  late String _selectedDay;
  late String _imageUrl;
  bool _updateEnrollmentKey = false;
  Uint8List? _pickedHeaderBytes;
  String? _pickedHeaderFileName;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descController = TextEditingController(text: widget.initialDescription);
    _timeController = TextEditingController(text: widget.initialTime);
    _roomController = TextEditingController(text: widget.initialRoom);
    _enrollmentKeyController = TextEditingController();
    _selectedDay = widget.initialDay;
    _imageUrl = widget.initialImageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    _enrollmentKeyController.dispose();
    super.dispose();
  }

  Future<void> _pickHeaderImage() async {
    try {
      final picked = await pickValidatedFile(
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
        unreadableMessage: 'Berkas foto tidak terbaca. Silakan pilih ulang.',
      );
      if (picked == null) return;
      DatabaseService.validateCourseHeaderFile(picked.bytes, picked.name);
      if (!mounted) return;
      setState(() {
        _pickedHeaderBytes = picked.bytes;
        _pickedHeaderFileName = picked.name;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceFirst('Invalid argument(s): ', ''));
    }
  }

  Future<void> _saveChanges() async {
    final cleanTitle = _titleController.text.trim();
    if (cleanTitle.isEmpty) {
      setState(() => _errorMessage = 'Nama mata kuliah wajib diisi.');
      return;
    }

    final hasNewPhoto = _pickedHeaderBytes != null && _pickedHeaderFileName != null;
    if (!hasNewPhoto && !DatabaseService.isValidCourseHeaderUri(_imageUrl)) {
      setState(() => _errorMessage = 'Foto header kursus wajib berformat PNG, JPG, atau JPEG.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      String finalImageUrl = _imageUrl;
      if (hasNewPhoto) {
        finalImageUrl = await DatabaseService.instance.uploadCourseHeaderImage(
          courseCode: widget.courseCode,
          fileBytes: _pickedHeaderBytes!,
          fileName: _pickedHeaderFileName!,
        );
      }

      final profile =
          AuthService.instance.cachedProfile ?? await AuthService.instance.currentProfile();
      final nextKey = _enrollmentKeyController.text.trim();
      await DatabaseService.instance.updateCourseDetails(
        courseCode: widget.courseCode,
        title: cleanTitle,
        description: _descController.text.trim(),
        imageUrl: finalImageUrl,
        day: _selectedDay,
        time: _timeController.text.trim(),
        room: _roomController.text.trim(),
        lecturerName: profile?.namaLengkap,
        enrollmentKey: nextKey,
        updateEnrollmentKey: _updateEnrollmentKey || nextKey.isNotEmpty,
      );

      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).pop(
        EditedCourseResult(
          title: cleanTitle,
          description: _descController.text.trim(),
          imageUrl: finalImageUrl,
          day: _selectedDay,
          time: _timeController.text.trim(),
          room: _roomController.text.trim(),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Gagal memperbarui kursus: $e';
        });
        await showAppStatusPopup(
          context: context,
          title: 'Gagal Memperbarui Kursus',
          message: 'Gagal memperbarui kursus: $e',
          type: AppStatusPopupType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.screenMargin,
          14,
          AppDimensions.screenMargin,
          MediaQuery.of(context).viewInsets.bottom + AppDimensions.space2Xl,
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
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Edit Kursus & Silabus', style: AppTypography.h2),
            const SizedBox(height: 4),
            Text(
              'Perbarui identitas kelas, jadwal, ruangan, dan foto header (PNG/JPG/JPEG, Maks 15 MB).',
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Foto Header Kursus *', style: labelStyle),
                Text(
                  'Wajib PNG / JPG / JPEG',
                  style: AppTypography.labelSm.copyWith(color: AppColors.primaryDark, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 132,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(
                  color: _errorMessage != null &&
                          _pickedHeaderBytes == null &&
                          !DatabaseService.isValidCourseHeaderUri(_imageUrl)
                      ? AppColors.error
                      : AppColors.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_pickedHeaderBytes != null)
                    Image.memory(_pickedHeaderBytes!, fit: BoxFit.cover)
                  else
                    AppNetworkImage(imageUrl: _imageUrl, fit: BoxFit.cover),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _pickHeaderImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black.withAlpha(185),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 34),
                        shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedFull),
                      ),
                      icon: const Icon(Icons.photo_camera_outlined, size: 15, color: Colors.white),
                      label: Text(
                        _pickedHeaderFileName ?? 'Pilih PNG / JPG / JPEG',
                        style: AppTypography.labelSm.copyWith(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('Nama Mata Kuliah', style: labelStyle),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Contoh: Metode Numerik'),
            ),
            const SizedBox(height: 14),
            Text('Deskripsi Kursus', style: labelStyle),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Tuliskan deskripsi singkat mata kuliah...'),
            ),
            const SizedBox(height: 14),
            Text('Jadwal Perkuliahan', style: labelStyle),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedDay,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu']
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDay = v ?? _selectedDay),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _timeController,
                    decoration: const InputDecoration(hintText: '08:00 - 10:30 WIB'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Ruangan', style: labelStyle),
            const SizedBox(height: 6),
            TextField(
              controller: _roomController,
              decoration: const InputDecoration(hintText: 'Contoh: Lab Komputer 1'),
            ),
            const SizedBox(height: 14),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              value: _updateEnrollmentKey,
              onChanged: (val) => setState(() => _updateEnrollmentKey = val ?? false),
              title: Text('Atur / Ubah Kunci Pendaftaran', style: labelStyle),
              subtitle: Text(
                'Centang dan kosongkan kolom di bawah bila ingin menonaktifkan kunci.',
                style: AppTypography.bodySm.copyWith(fontSize: 11),
              ),
            ),
            TextField(
              controller: _enrollmentKeyController,
              onChanged: (val) {
                if (val.trim().isNotEmpty && !_updateEnrollmentKey) {
                  setState(() => _updateEnrollmentKey = true);
                }
              },
              decoration: const InputDecoration(
                hintText: 'Isi kunci pendaftaran baru (opsional)',
                prefixIcon: Icon(Icons.vpn_key_outlined, size: 18),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: AppDimensions.roundedSm,
                ),
                child: Text(
                  _errorMessage!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.errorText, fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Navigator.of(context).pop();
                          },
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                    child: Text(
                      'Batal',
                      style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Simpan Perubahan',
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
