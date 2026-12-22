import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/models/schedule_model.dart';
import '../../core/models/user_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/home/course_card.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/schedule_card.dart';

class HomeScreen extends StatelessWidget {
  final List<ScheduleModel> schedules;
  final List<CourseModel> courses;
  final VoidCallback? onSeeAllSchedule;
  final bool isLoading;

  const HomeScreen({
    super.key,
    this.schedules = ScheduleModel.dummyToday,
    this.courses = CourseModel.dummyList,
    this.onSeeAllSchedule,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && courses.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: HomeSkeleton()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home_chatbot_fab',
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.chatbot),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.smart_toy_rounded, size: 20),
        label: Text(
          'Tanya AI',
          style: AppTypography.labelMd.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section (Greeting + Search Bar)
              ValueListenableBuilder<UserModel?>(
                valueListenable: AuthService.instance.profileNotifier,
                builder: (context, profile, _) {
                  final studentName = (profile?.namaLengkap.trim().isNotEmpty ?? false)
                      ? profile!.namaLengkap.trim()
                      : 'Arya Pratama';
                  return HomeHeader(
                    studentName: studentName,
                    readOnlySearch: true,
                    onSearchTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.exploreCourses);
                    },
                    onNotificationTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.notifications);
                    },
                  );
                },
              ),

              const SizedBox(height: AppDimensions.spaceSm),

              // Section 1: Jadwal Hari Ini
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Jadwal Hari Ini',
                          style: AppTypography.h2.copyWith(fontSize: 19),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: onSeeAllSchedule ??
                                () {
                                  Navigator.of(context).pushNamedAndRemoveUntil(
                                    AppRoutes.mainNavigation,
                                    (route) => false,
                                    arguments: 1,
                                  );
                                },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Text(
                                'Lihat Semua',
                                style: AppTypography.labelMd.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  if (schedules.isEmpty)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_available_rounded, color: AppColors.textSecondary, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tidak ada jadwal perkuliahan hari ini.',
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      height: 195,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                        itemCount: schedules.length,
                        separatorBuilder: (context, index) => const SizedBox(width: AppDimensions.spaceMd),
                        itemBuilder: (context, index) {
                          return ScheduleCard(
                            schedule: schedules[index],
                            onTap: onSeeAllSchedule,
                          );
                        },
                      ),
                    ),
                ],
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Section 2: Kursus Saya
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Kursus Saya',
                              style: AppTypography.h2.copyWith(fontSize: 19),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Text(
                                '${courses.length} Aktif',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    if (courses.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.auto_stories_outlined, size: 36, color: AppColors.textSecondary),
                            const SizedBox(height: 10),
                            Text('Belum ada mata kuliah diambil', style: AppTypography.labelLg),
                            const SizedBox(height: 4),
                            Text(
                              'Ambil mata kuliah dari katalog atau program studi Anda.',
                              style: AppTypography.bodySm,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.exploreCourses),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                              child: Text('Ambil Kursus', style: AppTypography.labelMd.copyWith(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: courses.length,
                        separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return CourseCard(
                            course: course,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.courseDetail,
                                arguments: {
                                  'courseName': course.title,
                                  'courseCode': course.code,
                                  'lecturerName': course.lecturer,
                                  'imageUrl': course.imageUrl,
                                  'description': course.description,
                                },
                              );
                            },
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
      ),
    );
  }
}
