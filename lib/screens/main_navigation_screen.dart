import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/config/supabase_config.dart';
import '../core/models/course_enrollment_model.dart';
import '../core/models/course_model.dart';
import '../core/models/schedule_model.dart';
import '../core/services/auth_service.dart';
import '../core/services/database_service.dart';
import '../core/theme/theme.dart';
import 'courses/explore_courses_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'schedule/student_schedule_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;
  late final Set<int> _visitedTabs;
  List<CourseModel> _courses = SupabaseConfig.client == null ? CourseModel.dummyList : [];
  bool _isLoadingCourses = SupabaseConfig.client != null;
  StreamSubscription<List<CourseEnrollmentModel>>? _enrollmentsSubscription;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _visitedTabs = {widget.initialIndex};
    _loadStudentDashboardData();
    _enrollmentsSubscription = DatabaseService.instance.enrollmentsStream.listen((enrollments) {
      if (mounted) _loadStudentDashboardData(enrollmentsOverride: enrollments);
    });
  }

  @override
  void dispose() {
    _enrollmentsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadStudentDashboardData({
    List<CourseEnrollmentModel>? enrollmentsOverride,
  }) async {
    if (SupabaseConfig.client == null) {
      await AuthService.instance.currentProfile();
      if (mounted) setState(() => _isLoadingCourses = false);
      return;
    }
    try {
      final coursesFuture = enrollmentsOverride != null
          ? DatabaseService.instance.resolveEnrolledCourses(enrollmentsOverride)
          : DatabaseService.instance.fetchMyEnrolledCourses();
      final results = await Future.wait<dynamic>([
        AuthService.instance.currentProfile(),
        coursesFuture,
      ]);
      if (mounted) {
        setState(() {
          _courses = results[1] as List<CourseModel>;
          _isLoadingCourses = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCourses = false);
    }
  }

  String _todayIndonesianDay() {
    const dayNames = {
      DateTime.monday: 'Senin',
      DateTime.tuesday: 'Selasa',
      DateTime.wednesday: 'Rabu',
      DateTime.thursday: 'Kamis',
      DateTime.friday: 'Jumat',
      DateTime.saturday: 'Sabtu',
    };
    return dayNames[DateTime.now().weekday] ?? 'Senin';
  }

  List<ScheduleModel> _buildTodaySchedules() {
    if (SupabaseConfig.client == null) return ScheduleModel.dummyToday;
    final todayDay = _todayIndonesianDay();
    return _courses
        .where((c) => c.scheduleDay.toLowerCase() == todayDay.toLowerCase())
        .map(
          (c) => ScheduleModel(
            time: c.scheduleClock,
            title: c.title,
            room: c.room,
            lecturer: c.lecturer,
            status: 'Terjadwal Hari Ini',
            sks: c.sks,
          ),
        )
        .toList();
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _visitedTabs.add(index);
      _currentIndex = index;
    });
  }

  List<Widget> get _pages => [
        HomeScreen(
          schedules: _buildTodaySchedules(),
          courses: _courses,
          onSeeAllSchedule: () => _selectTab(1),
          isLoading: _isLoadingCourses,
        ),
        if (_visitedTabs.contains(1))
          StudentScheduleScreen(
            courses: _courses,
            isLoading: _isLoadingCourses,
          )
        else
          const SizedBox.shrink(),
        if (_visitedTabs.contains(2))
          ExploreCoursesScreen(
            onBackToHome: () => _selectTab(0),
          )
        else
          const SizedBox.shrink(),
        if (_visitedTabs.contains(3))
          const ProfileScreen()
        else
          const SizedBox.shrink(),
      ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          _selectTab(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Material(
          color: AppColors.background,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 0.8),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 12,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 60,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      index: 0,
                      label: 'Beranda',
                      icon: Icons.home_rounded,
                      unselectedIcon: Icons.home_outlined,
                    ),
                    _buildNavItem(
                      index: 1,
                      label: 'Jadwal',
                      icon: Icons.calendar_today_rounded,
                      unselectedIcon: Icons.calendar_today_outlined,
                    ),
                    _buildNavItem(
                      index: 2,
                      label: 'Kursus',
                      icon: Icons.school_rounded,
                      unselectedIcon: Icons.school_outlined,
                    ),
                    _buildNavItem(
                      index: 3,
                      label: 'Profil',
                      icon: Icons.person_rounded,
                      unselectedIcon: Icons.person_outline_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required IconData unselectedIcon,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectTab(index),
        child: SizedBox(
          height: double.infinity,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? icon : unselectedIcon,
                  size: 24,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppTypography.labelSm.copyWith(
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
