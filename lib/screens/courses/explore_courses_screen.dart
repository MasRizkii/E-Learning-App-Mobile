import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import 'course_detail_screen.dart';

class ExploreCoursesScreen extends StatefulWidget {
  const ExploreCoursesScreen({super.key});

  @override
  State<ExploreCoursesScreen> createState() => _ExploreCoursesScreenState();
}

class _ExploreCoursesScreenState extends State<ExploreCoursesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  final List<String> _categories = const [
    'Semua',
    'Semester 3',
    'Semester 5',
    'Semester 7',
    'Peminatan',
  ];

  final List<CourseModel> _allCourses = const [
    CourseModel(
      id: 'TIK2610W',
      title: 'Metode Numerik',
      code: 'TIK2610W',
      lecturer: 'Dr. Budi Utomo',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK3020W',
      title: 'Pemodelan & Simulasi Komputer',
      code: 'TIK3020W',
      lecturer: 'Dr. Budi Utomo',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TSM2010W',
      title: 'Jaringan Komputer Lanjut',
      code: 'TSM2010W',
      lecturer: 'Ir. Suryanto, M.T',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1544197150-b99a580bb7a8?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TKM2040W',
      title: 'Rekayasa Perangkat Lunak Terapan',
      code: 'TKM2040W',
      lecturer: 'Dewi Anggraini, M.Kom',
      sks: '4 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK3050W',
      title: 'Kecerdasan Komputasional & AI',
      code: 'TIK3050W',
      lecturer: 'Siti Rahmawati, Ph.D',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780efad99a?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK4010W',
      title: 'Data Science & Big Data Analytics',
      code: 'TIK4010W',
      lecturer: 'Ahmad Fauzi, M.Cs',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=600&auto=format&fit=crop&q=80',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseModel> get _filteredCourses {
    return _allCourses.where((course) {
      final matchesQuery = course.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          course.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          course.lecturer.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesQuery;
    }).toList();
  }

  void _showEnrollmentBottomSheet(CourseModel course) {
    final passwordController = TextEditingController();
    bool obscure = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppDimensions.screenMargin,
                right: AppDimensions.screenMargin,
                top: AppDimensions.spaceLg,
                bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom + AppDimensions.space2Xl,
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
                        color: AppColors.surfaceSunken,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedSm,
                        ),
                        child: const Icon(Icons.key_rounded, color: AppColors.primaryDark, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pendaftaran Kursus',
                              style: AppTypography.h2.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${course.title} (${course.code})',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    'Masukkan Password Kursus (Enrollment Key) yang diberikan oleh Dosen Pengampu untuk bergabung.',
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  TextField(
                    controller: passwordController,
                    obscureText: obscure,
                    autofocus: true,
                    style: AppTypography.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Contoh: MATKUL2026',
                      prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textSecondary),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () {
                          setModalState(() => obscure = !obscure);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.space2Xl),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(bottomSheetCtx).pop(),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedSm,
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final key = passwordController.text.trim();
                            if (key.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Harap masukkan password pendaftaran kursus.'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }

                            // Close modal
                            Navigator.of(bottomSheetCtx).pop();

                            // Show Green Success SnackBar (#10B981)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Kursus berhasil ditambahkan!'),
                                backgroundColor: Color(0xFF10B981),
                                duration: Duration(seconds: 2),
                              ),
                            );

                            // Navigate to CourseDetailScreen
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailScreen(
                                  courseName: course.title,
                                  courseCode: course.code,
                                  lecturerName: course.lecturer,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedSm,
                            ),
                          ),
                          child: Text(
                            'Daftar Sekarang',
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Pencarian & Katalog Kursus', style: AppTypography.h2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Search Box & Category Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: AppTypography.bodyMd,
                  decoration: InputDecoration(
                    hintText: 'Cari mata kuliah, kode prodi, dosen...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.surface,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            cat,
                            style: AppTypography.labelSm.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Course Catalog List
          Expanded(
            child: _filteredCourses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text('Mata kuliah tidak ditemukan', style: AppTypography.h2.copyWith(fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('Coba cari dengan kata kunci kode prodi atau nama dosen.', style: AppTypography.bodySm),
                      ],
                    ),
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenMargin,
                      vertical: AppDimensions.spaceMd,
                    ),
                    itemCount: _filteredCourses.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                    itemBuilder: (context, index) {
                      final course = _filteredCourses[index];

                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showEnrollmentBottomSheet(course),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Course Thumbnail
                                  ClipRRect(
                                    borderRadius: AppDimensions.roundedSm,
                                    child: AppNetworkImage(
                                      imageUrl: course.imageUrl,
                                      width: 84,
                                      height: 84,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySubtle,
                                                borderRadius: AppDimensions.roundedFull,
                                              ),
                                              child: Text(
                                                course.code,
                                                style: AppTypography.labelSm.copyWith(
                                                  color: AppColors.primaryDark,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              course.sks,
                                              style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          course.title,
                                          style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          course.lecturer,
                                          style: AppTypography.bodySm.copyWith(fontSize: 12),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.lock_outline_rounded, size: 13, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Kunci Pendaftaran (Key)',
                                              style: AppTypography.labelSm.copyWith(
                                                color: AppColors.textSecondary,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 22),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
