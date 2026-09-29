import 'package:flutter/material.dart';
import '../../core/models/course_model.dart';
import '../../core/models/schedule_model.dart';
import '../../core/theme/theme.dart';
import '../../widgets/home/course_card.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/schedule_card.dart';
import '../courses/course_detail_screen.dart';
import '../courses/explore_courses_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<ScheduleModel> schedules;
  final List<CourseModel> courses;

  const HomeScreen({
    super.key,
    this.schedules = ScheduleModel.dummyToday,
    this.courses = CourseModel.dummyList,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section (Greeting + Search Bar)
              HomeHeader(
                readOnlySearch: true,
                onSearchTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ExploreCoursesScreen()),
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
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            'Lihat Semua',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                      itemCount: schedules.length,
                      separatorBuilder: (context, index) => const SizedBox(width: AppDimensions.spaceMd),
                      itemBuilder: (context, index) {
                        return ScheduleCard(schedule: schedules[index]);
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
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: const Icon(
                            Icons.sort_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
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
