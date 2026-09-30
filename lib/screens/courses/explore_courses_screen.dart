import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';

class ExploreCourseItem {
  final String id;
  final String title;
  final String code;
  final String lecturer;
  final String sks;
  final String categoryTag; // e.g. "Wajib", "Peminatan AI", "Wajib Bersama", "Pilihan Prodi"
  final String filterType; // "tik", "sem5", "faculty", "elective"
  final String imageUrl;
  final bool requiresKey;

  const ExploreCourseItem({
    required this.id,
    required this.title,
    required this.code,
    required this.lecturer,
    required this.sks,
    required this.categoryTag,
    required this.filterType,
    required this.imageUrl,
    this.requiresKey = true,
  });
}

class ExploreCoursesScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const ExploreCoursesScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<ExploreCoursesScreen> createState() => _ExploreCoursesScreenState();
}

class _ExploreCoursesScreenState extends State<ExploreCoursesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final List<ExploreCourseItem> _courses = const [
    ExploreCourseItem(
      id: 'TIK2610W',
      title: 'Metode Numerik',
      code: 'TIK2610W',
      lecturer: 'Dr. Budi Utomo',
      sks: '3 SKS',
      categoryTag: 'Wajib Prodi TIK',
      filterType: 'tik',
      imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=600&auto=format&fit=crop&q=80',
    ),
    ExploreCourseItem(
      id: 'TIK3102W',
      title: 'Kecerdasan Buatan & Jaringan Syaraf',
      code: 'TIK3102W',
      lecturer: 'Siti Rahmawati, Ph.D',
      sks: '3 SKS',
      categoryTag: 'Peminatan AI',
      filterType: 'sem5',
      imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780efad99a?w=600&auto=format&fit=crop&q=80',
    ),
    ExploreCourseItem(
      id: 'FIS2101W',
      title: 'Fisika Lanjut & Komputasi',
      code: 'FIS2101W',
      lecturer: 'Prof. Ir. Hendra Prasetyo',
      sks: '3 SKS',
      categoryTag: 'Wajib Bersama Fakultas',
      filterType: 'faculty',
      imageUrl: 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=600&auto=format&fit=crop&q=80',
    ),
    ExploreCourseItem(
      id: 'DKV1204W',
      title: 'Desain Antarmuka Pengguna (UI/UX)',
      code: 'DKV1204W',
      lecturer: 'Anissa Larasati, M.Ds',
      sks: '2 SKS',
      categoryTag: 'Pilihan Prodi',
      filterType: 'elective',
      imageUrl: 'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?w=600&auto=format&fit=crop&q=80',
    ),
    ExploreCourseItem(
      id: 'TIK4001',
      title: 'Tugas Akhir 1 & Riset Komputasi',
      code: 'TIK4001',
      lecturer: 'Dr. Budi Utomo, M.Kom',
      sks: '4 SKS',
      categoryTag: 'Wajib Kelulusan',
      filterType: 'tik',
      imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=600&auto=format&fit=crop&q=80',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.mainNavigation,
        (route) => false,
      );
    }
  }

  List<ExploreCourseItem> get _filteredCourses {
    if (_searchQuery.trim().isEmpty) return _courses;
    final query = _searchQuery.toLowerCase();
    return _courses.where((course) {
      return course.title.toLowerCase().contains(query) ||
          course.code.toLowerCase().contains(query) ||
          course.lecturer.toLowerCase().contains(query);
    }).toList();
  }

  void _showEnrollModal(ExploreCourseItem course) {
    final passwordController = TextEditingController();
    bool obscure = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppDimensions.screenMargin,
                right: AppDimensions.screenMargin,
                top: AppDimensions.spaceLg,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + AppDimensions.space2Xl,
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
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedSm,
                        ),
                        child: const Icon(Icons.key_rounded, color: AppColors.primaryDark, size: 24),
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
                    'Masukkan Password Kursus (Enrollment Key) yang telah diberikan oleh Dosen Pengampu untuk mengakses silabus dan tugas.',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  TextField(
                    controller: passwordController,
                    obscureText: obscure,
                    autofocus: true,
                    style: AppTypography.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Contoh: KUNCI2026',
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
                          onPressed: () => Navigator.of(modalCtx).pop(),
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

                            Navigator.of(modalCtx).pop();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Kursus berhasil ditambahkan!'),
                                backgroundColor: Color(0xFF10B981),
                                duration: Duration(seconds: 2),
                              ),
                            );

                            Navigator.of(context).pushNamed(
                              AppRoutes.courseDetail,
                              arguments: {
                                'courseName': course.title,
                                'courseCode': course.code,
                                'lecturerName': course.lecturer,
                              },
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
    final filtered = _filteredCourses;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.textPrimary,
          tooltip: 'Kembali ke Beranda',
          onPressed: _handleBack,
        ),
        title: Text(
          'Eksplorasi Kursus',
          style: AppTypography.h2.copyWith(fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Search Input Container
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenMargin,
                vertical: 10,
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: AppTypography.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Cari metode numerik, kode, atau nama matkul...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 22, color: AppColors.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.cancel_rounded, size: 18, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      fillColor: AppColors.surface,
                      filled: true,
                      border: const OutlineInputBorder(
                        borderRadius: AppDimensions.roundedMd,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Active Filter Summary & Result Count Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenMargin,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Menampilkan ${filtered.length} Kursus Tersedia',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'KRS Terbuka',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Vertical Course Cards List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text('Kursus tidak ditemukan', style: AppTypography.h2.copyWith(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Coba gunakan kata kunci lain atau pilih filter "Semua".', style: AppTypography.bodySm),
                        ],
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(
                        left: AppDimensions.screenMargin,
                        right: AppDimensions.screenMargin,
                        bottom: 90,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                      itemBuilder: (context, index) {
                        final course = filtered[index];

                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppDimensions.roundedMd,
                            border: Border.all(color: AppColors.border),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x05000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _showEnrollModal(course),
                              child: Padding(
                                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Visual Header / Banner Art with Gradient and "Butuh Kunci" Badge
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: AppDimensions.roundedSm,
                                          child: AppNetworkImage(
                                            imageUrl: course.imageUrl,
                                            height: 110,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withAlpha(240),
                                              borderRadius: AppDimensions.roundedFull,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.lock_rounded, size: 12, color: AppColors.primaryDark),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Butuh Kunci',
                                                  style: AppTypography.labelSm.copyWith(
                                                    color: AppColors.primaryDark,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // Content Info Row
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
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
                                                    '• ${course.categoryTag}',
                                                    style: AppTypography.labelSm.copyWith(
                                                      color: AppColors.textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                course.title,
                                                style: AppTypography.h2.copyWith(fontSize: 16),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${course.lecturer} • ${course.sks}',
                                                style: AppTypography.bodySm.copyWith(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.chevron_right_rounded,
                                            size: 20,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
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
      ),
    );
  }
}
