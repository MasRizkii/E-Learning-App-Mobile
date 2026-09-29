import 'package:flutter/material.dart';
import '../../core/models/syllabus_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/course/weekly_syllabus_card.dart';
import '../materials/material_detail_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String lecturerName;
  final List<SyllabusModel> syllabi;

  const CourseDetailScreen({
    super.key,
    this.courseName = 'Metode Numerik',
    this.courseCode = 'TIK2610W',
    this.lecturerName = 'Dr. Budi Utomo',
    this.syllabi = SyllabusModel.dummySyllabus,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  int _activeTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                  height: 240,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const AppNetworkImage(
                        imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900&auto=format&fit=crop&q=80',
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
                              Colors.black.withAlpha(120),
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

            // Course Header Information
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    widget.courseName,
                    style: AppTypography.headlineLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Advanced Computational & Numerical Analysis • ${widget.courseCode}',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Lecturer Profile Row Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppDimensions.roundedMd,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              'BU',
                              style: AppTypography.labelMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.lecturerName,
                                style: AppTypography.labelMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text('Dosen Pengampu', style: AppTypography.bodySm),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Tab Navigation Pills
                  Row(
                    children: [
                      _buildTabPill(index: 0, label: 'Materi (${widget.syllabi.length})'),
                      const SizedBox(width: 8),
                      _buildTabPill(index: 1, label: 'Pengumuman'),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.space2Xl),

                  // Progress Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Materi Perkuliahan', style: AppTypography.h2.copyWith(fontSize: 18)),
                          const SizedBox(height: 2),
                          Text('Kurikulum semester ganjil', style: AppTypography.bodySm),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text('2 / ${widget.syllabi.length} Selesai', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceLg),

                  // Weekly Curriculum List
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.syllabi.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                    itemBuilder: (context, index) {
                      final item = widget.syllabi[index];
                      return WeeklySyllabusCard(
                        syllabus: item,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MaterialDetailScreen(
                                weekLabel: item.weekLabel,
                                topicTitle: item.title,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppDimensions.space4Xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabPill({required int index, required String label}) {
    final isActive = _activeTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: AppDimensions.roundedFull,
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
