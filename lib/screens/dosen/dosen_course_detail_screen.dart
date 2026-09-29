import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/status_badge.dart';
import 'create_material_screen.dart';

class DosenCourseDetailScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String sks;
  final String imageUrl;

  const DosenCourseDetailScreen({
    super.key,
    required this.courseName,
    required this.courseCode,
    this.sks = '3 SKS',
    this.imageUrl = 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900&auto=format&fit=crop&q=80',
  });

  @override
  State<DosenCourseDetailScreen> createState() => _DosenCourseDetailScreenState();
}

class _DosenCourseDetailScreenState extends State<DosenCourseDetailScreen> {
  late List<SyllabusModel> _syllabusList;

  @override
  void initState() {
    super.initState();
    _syllabusList = List.from(SyllabusModel.dummySyllabus);
  }

  void _navigateToAddMaterial() async {
    final result = await Navigator.of(context).push<SyllabusModel>(
      MaterialPageRoute(
        builder: (_) => CreateMaterialScreen(
          courseName: widget.courseName,
          courseCode: widget.courseCode,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _syllabusList.add(result);
        _syllabusList.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
      });
    }
  }

  void _navigateToEditMaterial(SyllabusModel item, int index) async {
    final result = await Navigator.of(context).push<SyllabusModel>(
      MaterialPageRoute(
        builder: (_) => CreateMaterialScreen(
          courseName: widget.courseName,
          courseCode: widget.courseCode,
          existingSyllabus: item,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _syllabusList[index] = result;
      });
    }
  }

  void _confirmDelete(SyllabusModel item, int index) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
          title: Text('Hapus Materi Minggu ${item.weekNumber}?', style: AppTypography.h2),
          content: Text(
            'Materi "${item.title}" beserta tugas yang terkait akan dihapus dari kursus ini.',
            style: AppTypography.bodyMd,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text('Batal', style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                setState(() {
                  _syllabusList.removeAt(index);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Materi Minggu ${item.weekNumber} berhasil dihapus.'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text('Hapus', style: AppTypography.labelMd.copyWith(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddMaterial,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Tambah Materi',
          style: AppTypography.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-bleed Cover Banner with Floating Back Button
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppNetworkImage(
                        imageUrl: widget.imageUrl,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withAlpha(80),
                              Colors.transparent,
                              Colors.black.withAlpha(140),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: AppDimensions.screenMarginMobile, top: 12),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: AppDimensions.backButtonOverlayShadow,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Course Details Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLg),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          widget.courseCode,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          widget.sks,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people_alt_outlined, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '42 Mahasiswa',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    widget.courseName,
                    style: AppTypography.headlineLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // CMS Action Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kelola Silabus Mingguan', style: AppTypography.h2.copyWith(fontSize: 18)),
                          const SizedBox(height: 2),
                          Text('${_syllabusList.length} Sesi Terjadwal', style: AppTypography.bodySm),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: _navigateToAddMaterial,
                        icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
                        label: Text(
                          'Tambah Sesi',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceMd),

                  // Weekly List with Edit & Delete Actions
                  if (_syllabusList.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Text(
                        'Belum ada materi mingguan. Tekan "Tambah Sesi" untuk membuat.',
                        style: AppTypography.bodySm,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _syllabusList.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                      itemBuilder: (context, index) {
                        final item = _syllabusList[index];
                        final hasAssignment = item.status == SyllabusStatus.active;

                        return Container(
                          padding: const EdgeInsets.all(AppDimensions.spaceLg),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppDimensions.roundedMd,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(item.weekLabel, style: AppTypography.bodySm),
                                      const SizedBox(width: 8),
                                      hasAssignment
                                          ? const StatusBadge(label: 'Ada Tugas', variant: BadgeVariant.warning)
                                          : const StatusBadge(label: 'Materi Kuliah', variant: BadgeVariant.primary),
                                    ],
                                  ),
                                  // Edit & Delete Action Buttons
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        tooltip: 'Edit Materi',
                                        onPressed: () => _navigateToEditMaterial(item, index),
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        tooltip: 'Hapus Materi',
                                        onPressed: () => _confirmDelete(item, index),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.title,
                                style: AppTypography.labelLg.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
