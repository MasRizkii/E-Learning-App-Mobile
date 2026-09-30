import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/course_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/theme.dart';
import 'dosen_courses_screen.dart';
import 'dosen_dashboard_screen.dart';
import 'dosen_profile_screen.dart';
import 'dosen_schedule_screen.dart';

class DosenHomeScreen extends StatefulWidget {
  final int initialIndex;

  const DosenHomeScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<DosenHomeScreen> createState() => _DosenHomeScreenState();
}

class _DosenHomeScreenState extends State<DosenHomeScreen> {
  int _currentIndex = 0;
  List<CourseModel> _dosenCourses = List.from(CourseModel.dummyList);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    if (_dosenCourses.isEmpty) {
      _dosenCourses = List.from(CourseModel.dummyList);
    }
  }

  @override
  void didUpdateWidget(covariant DosenHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      setState(() {
        _currentIndex = widget.initialIndex;
      });
    }
  }

  void _navigateToAddCourse() async {
    final result = await Navigator.of(context).pushNamed<CourseModel>(AppRoutes.createCourse);

    if (result != null) {
      setState(() {
        _dosenCourses.insert(0, result);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mata kuliah "${result.title}" berhasil dibuat!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Standardized Tab Order matching Stitch & App Navigation:
    // Tab 0: Dasbor / Beranda
    // Tab 1: Jadwal
    // Tab 2: Kursus
    // Tab 3: Profil
    final pages = [
      DosenDashboardScreen(
        onAddCourse: _navigateToAddCourse,
        courses: _dosenCourses,
        onTapSchedule: () => setState(() => _currentIndex = 1),
        onTapCourses: () => setState(() => _currentIndex = 2),
      ),
      const DosenScheduleScreen(),
      DosenCoursesScreen(
        courses: _dosenCourses,
        onAddCourse: _navigateToAddCourse,
      ),
      const DosenProfileScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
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
                      label: 'Dasbor',
                      icon: Icons.dashboard_rounded,
                      unselectedIcon: Icons.dashboard_outlined,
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
                      icon: Icons.menu_book_rounded,
                      unselectedIcon: Icons.menu_book_outlined,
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
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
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
