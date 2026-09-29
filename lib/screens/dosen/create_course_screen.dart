import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';

class CreateCourseScreen extends StatefulWidget {
  const CreateCourseScreen({super.key});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  final _codeController = TextEditingController(text: 'TIK');
  final _titleController = TextEditingController();
  final _scheduleController = TextEditingController(text: 'Senin, 08:00 - 10:30 WIB');
  int _selectedSks = 3;

  String _selectedBanner = 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=600&auto=format&fit=crop&q=80';

  final List<String> _bannerPresets = const [
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=600&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?w=600&auto=format&fit=crop&q=80',
  ];

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _scheduleController.dispose();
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Buat Mata Kuliah Baru', style: AppTypography.h2),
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
              // Info Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Format kode unik menggunakan singkatan Program Studi (contoh: TIK2610W, TSM102, TKM301).',
                        style: AppTypography.bodySm.copyWith(color: AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Kode ID Prodi
              Text('Kode Mata Kuliah / ID Prodi', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: TIK2610W',
                  prefixIcon: Icon(Icons.qr_code_rounded, size: 20, color: AppColors.textSecondary),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kode mata kuliah wajib diisi';
                  }
                  if (val.trim().length < 4) {
                    return 'Kode mata kuliah minimal 4 karakter (misal: TIK01)';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Nama Mata Kuliah
              Text('Nama Mata Kuliah', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: AppTypography.bodyMd,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Sistem Operasi Terdistribusi',
                  prefixIcon: Icon(Icons.school_outlined, size: 20, color: AppColors.textSecondary),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama mata kuliah tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // SKS & Jadwal Row
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bobot SKS', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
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
                              value: _selectedSks,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                              items: [1, 2, 3, 4, 6].map((sks) {
                                return DropdownMenuItem<int>(
                                  value: sks,
                                  child: Text('$sks SKS', style: AppTypography.bodyMd),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedSks = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Jadwal Perkuliahan', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _scheduleController,
                          style: AppTypography.bodyMd,
                          decoration: const InputDecoration(
                            hintText: 'Hari & Jam Kuliah',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Banner Image Preset Selector
              Text('Pilih Gambar Sampul / Banner', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _bannerPresets.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final banner = _bannerPresets[index];
                    final isSelected = _selectedBanner == banner;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedBanner = banner),
                      child: Container(
                        width: 110,
                        decoration: BoxDecoration(
                          borderRadius: AppDimensions.roundedSm,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 2.5 : 1.0,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AppNetworkImage(
                              imageUrl: banner,
                              fit: BoxFit.cover,
                            ),
                            if (isSelected)
                              Container(
                                color: Colors.black.withAlpha(80),
                                child: const Center(
                                  child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Submit Button
              ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedSm,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_circle_outline_rounded, size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Buat Mata Kuliah',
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
