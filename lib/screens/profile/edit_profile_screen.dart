import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/picked_file_bytes.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/profile/avatar_crop_dialog.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: 'Jordan Pratama');
  final _nimController = TextEditingController(text: 'TIK2023001');
  final _emailController = TextEditingController(text: 'jordan@universitas.ac.id');
  final _prodiController = TextEditingController(text: 'Teknik Informatika');
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureNewPass = true;
  bool _obscureConfirmPass = true;
  bool _isSaving = false;
  bool _isDosen = false;
  Uint8List? _rawAvatarBytes;
  Uint8List? _avatarBytes;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    final cached = AuthService.instance.cachedProfile;
    if (cached != null) {
      _isDosen = cached.isDosen;
      _avatarUrl = AuthService.instance.resolveAvatarUrl(cached.avatarUrl);
      _applyProfile(cached.namaLengkap, cached.identifierId, cached.email, cached.programStudi);
    }
    _loadCurrentProfile();
  }

  void _applyProfile(String name, String nim, String email, String prodi) {
    final authEmail = SupabaseConfig.client?.auth.currentUser?.email?.trim();
    final effectiveEmail = (authEmail != null && authEmail.isNotEmpty) ? authEmail : email;
    if (name.isNotEmpty) _nameController.text = name;
    if (nim.trim().isNotEmpty) {
      _nimController.text = nim.trim();
    } else if (SupabaseConfig.client != null) {
      _nimController.text = '';
    }
    if (effectiveEmail.isNotEmpty) _emailController.text = effectiveEmail;
    if (prodi.isNotEmpty) _prodiController.text = prodi;
  }

  Future<void> _loadCurrentProfile() async {
    final client = SupabaseConfig.client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      final profile = await AuthService.instance.currentProfile(forceRefresh: true);
      if (profile == null) return;
      final resolvedAvatar = AuthService.instance.resolveAvatarUrl(profile.avatarUrl);
      if (!mounted) return;
      setState(() {
        _isDosen = profile.isDosen;
        _applyProfile(
          profile.namaLengkap,
          profile.identifierId,
          profile.email,
          profile.programStudi,
        );
        if (resolvedAvatar != null) _avatarUrl = resolvedAvatar;
      });
    } catch (_) {}
  }

  Future<void> _pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final bytes = await readPickedFileBytes(file);
    if (file.size > 15 * 1024 * 1024 || bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto harus JPG/PNG dengan ukuran maksimal 15 MB.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    _rawAvatarBytes = bytes;
    if (!mounted) return;
    final croppedBytes = await showAvatarCropDialog(context, bytes);
    if (!mounted) return;
    if (croppedBytes != null) {
      setState(() => _avatarBytes = croppedBytes);
    }
  }

  Future<void> _recropAvatar() async {
    final source = _rawAvatarBytes ?? _avatarBytes;
    if (source == null || !mounted) return;
    final croppedBytes = await showAvatarCropDialog(context, source);
    if (!mounted) return;
    if (croppedBytes != null) {
      setState(() => _avatarBytes = croppedBytes);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _prodiController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_newPasswordController.text.isNotEmpty &&
        _newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi kata sandi tidak cocok.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final client = SupabaseConfig.client;
      final user = client?.auth.currentUser;
      if (client != null && user != null) {
        String? avatarPath;
        if (_avatarBytes != null) {
          avatarPath = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.png';
          await client.storage.from('profile-avatars').uploadBinary(
            avatarPath,
            _avatarBytes!,
            fileOptions: const FileOptions(contentType: 'image/png', upsert: false),
          );
        }
        final cleanNim = _nimController.text.trim();
        final payload = <String, dynamic>{
          'nama_lengkap': _nameController.text.trim(),
          'nim': cleanNim,
          'email': _emailController.text.trim(),
          'program_studi': _prodiController.text.trim(),
          'updated_at': DateTime.now().toIso8601String(),
        };
        if (avatarPath != null) {
          payload['avatar_url'] = avatarPath;
        }
        await client.from('profiles').update(payload).eq('id', user.id);
        await AuthService.instance.refreshProfile();
        if (_newPasswordController.text.isNotEmpty) {
          await client.auth.updateUser(UserAttributes(password: _newPasswordController.text));
        }
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        final msg = e.code == '23505'
            ? '${_isDosen ? "NIDN / NIP" : "NIM"} "${_nimController.text.trim()}" sudah terdaftar pada akun lain.'
            : 'Gagal menyimpan profil: ${e.message}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      }
      return;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e'), backgroundColor: AppColors.error));
      return;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Profil diperbarui'),
        content: const Text('Perubahan profil dan foto berhasil disimpan.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        title: 'Edit Profil',
        subtitle: 'Universitas Wahid Hasyim',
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
              // Avatar Edit Center
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.surface, width: 3),
                          ),
                          child: ClipOval(
                            child: _avatarBytes != null
                                ? Image.memory(_avatarBytes!, fit: BoxFit.cover)
                                : AppNetworkImage(
                                    imageUrl: _avatarUrl ??
                                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400&auto=format&fit=crop&q=80',
                                    fit: BoxFit.cover,
                                    placeholderIcon: Icons.person_rounded,
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickAvatar,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x20000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: _pickAvatar,
                          icon: const Icon(Icons.photo_library_outlined, size: 16, color: AppColors.primaryDark),
                          label: Text(
                            'Pilih & Potong Foto',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (_avatarBytes != null || _rawAvatarBytes != null) ...[
                          const SizedBox(width: 4),
                          TextButton.icon(
                            onPressed: _recropAvatar,
                            icon: const Icon(Icons.crop_rounded, size: 16, color: AppColors.primaryDark),
                            label: Text(
                              'Potong Ulang',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Nama Lengkap
              Text('Nama Lengkap', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textSecondary),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nama tidak boleh kosong';
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // NIM / NIDN (Editable & Wajib Diisi)
              Text(
                _isDosen
                    ? 'Nomor Induk Dosen Nasional (NIDN / NIP)'
                    : 'Nomor Induk Mahasiswa (NIM)',
                style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nimController,
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: _isDosen
                      ? 'Masukkan NIDN / NIP Anda (contoh: 0611088501)'
                      : 'Masukkan NIM Anda (contoh: 23103041087)',
                  prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: AppColors.textSecondary),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return _isDosen ? 'NIDN / NIP wajib diisi' : 'NIM wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Email
              Text('Email Kampus', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.mail_outline_rounded, size: 20, color: AppColors.textSecondary),
                ),
                validator: (val) {
                  if (val == null || !val.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Program Studi (Read Only)
              Text('Program Studi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _prodiController,
                readOnly: true,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                decoration: const InputDecoration(
                  fillColor: AppColors.surfaceSunken,
                  prefixIcon: Icon(Icons.school_outlined, size: 20, color: AppColors.textSecondary),
                  suffixIcon: Icon(Icons.lock_rounded, size: 16, color: AppColors.textSecondary),
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Section: Keamanan Akun
              Text(
                'KEAMANAN AKUN',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // Password Baru
              Text('Kata Sandi Baru', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _newPasswordController,
                obscureText: _obscureNewPass,
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Kosongkan jika tidak ingin mengubah',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNewPass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscureNewPass = !_obscureNewPass),
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Konfirmasi Password Baru
              Text('Konfirmasi Kata Sandi Baru', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPass,
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Ulangi kata sandi baru',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPass = !_obscureConfirmPass),
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Simpan Button
              ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedSm,
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save_outlined, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Simpan Perubahan',
                            style: AppTypography.labelLg.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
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
