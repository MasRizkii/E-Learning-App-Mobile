import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/app_network_image.dart';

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
  bool _obscureEnrollmentKey = true;

  String _selectedBanner = 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&auto=format&fit=crop&q=80';

  final List<String> _bannerPresets = const [
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=800&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?w=800&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=800&auto=format&fit=crop&q=80',
  ];

  @override
  void dispose() {
    _prodiController.dispose();
    _codeController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _enrollmentKeyController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final newCourse = CourseModel(
      id: _codeController.text.trim().toUpperCase(),
      title: _titleController.text.trim(),
      code: _codeController.text.trim().toUpperCase(),
      lecturer: 'Dr. Budi Utomo',
      sks: '$_selectedSks SKS',
      imageUrl: _selectedBanner,
      scheduleTime: 'Senin, 08:00 - 10:30 WIB',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mata kuliah "${newCourse.title}" berhasil dibuat!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );

    Navigator.of(context).pop(newCourse);
  }

  @override
  Widget build(BuildContext context) {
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
                'Buat Kursus Baru',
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
              // Subheader Context
              Row(
                children: [
                  const Icon(Icons.school_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Tambah Mata Kuliah • Buka Kelas Baru Semester Ganjil',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Sampul Kursus (16:9 Banner Preview & Presets)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Sampul Kursus', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                  Text('Rekomendasi 16:9', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(
                      imageUrl: _selectedBanner,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(120),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(160),
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.photo_library_outlined, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('Pilih Preset', style: AppTypography.labelSm.copyWith(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Banner Preset Thumbnails
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    for (int index = 0; index < _bannerPresets.length; index++) ...[
                      if (index > 0) const SizedBox(width: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _selectedBanner = _bannerPresets[index]),
                        child: Container(
                          width: 84,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: AppDimensions.roundedSm,
                            border: Border.all(
                              color: _bannerPresets[index] == _selectedBanner ? AppColors.primary : AppColors.border,
                              width: _bannerPresets[index] == _selectedBanner ? 2.5 : 1.0,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: AppNetworkImage(
                            imageUrl: _bannerPresets[index],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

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
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                  ),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 20),
                label: Text(
                  'Simpan & Buat Kursus',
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
