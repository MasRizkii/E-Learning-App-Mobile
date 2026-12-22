import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/database_service.dart';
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
  late int _currentIndex;
  late final Set<int> _visitedTabs;
  List<CourseModel> _courses = [];
  bool _isLoading = SupabaseConfig.client != null;
  bool _isFetchingCourses = false;
  RealtimeChannel? _coursesChannel;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _visitedTabs = {widget.initialIndex};
    _subscribeRealtimeCourses();
    _loadCourses();
  }

  void _subscribeRealtimeCourses() {
    final client = SupabaseConfig.client;
    if (client == null) return;
    final currentUid = client.auth.currentUser?.id;
    final channel = client.channel('dosen-home-courses-live');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'courses',
      callback: (_) {
        if (mounted) _loadCourses();
      },
    );
    if (currentUid != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'profiles',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'id',
          value: currentUid,
        ),
        callback: (_) {
          if (mounted) _loadCourses();
        },
      );
    }
    channel.subscribe();
    _coursesChannel = channel;
  }

  @override
  void dispose() {
    final channel = _coursesChannel;
    if (channel != null) {
      SupabaseConfig.client?.removeChannel(channel);
    }
    super.dispose();
  }

  Future<void> _loadCourses() async {
    if (_isFetchingCourses) return;
    _isFetchingCourses = true;
    try {
      final courses = await DatabaseService.instance.fetchCourses(onlyCurrentLecturer: true);
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    } finally {
      _isFetchingCourses = false;
    }
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _visitedTabs.add(index);
      _currentIndex = index;
    });
    if (index == 0 || index == 2) {
      _loadCourses();
    }
  }

  @override
  void didUpdateWidget(covariant DosenHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      setState(() {
        _visitedTabs.add(widget.initialIndex);
        _currentIndex = widget.initialIndex;
      });
    }
  }

  void _addCourseToList(CourseModel result) {
    setState(() {
      final cleanCode = result.courseCode.trim().toUpperCase();
      _courses.removeWhere((c) => c.courseCode.trim().toUpperCase() == cleanCode);
      _courses.insert(0, result);
    });
    _loadCourses();
  }

  void _navigateToAddCourse() async {
    final result = await Navigator.of(context).pushNamed(AppRoutes.createCourse);
    if (result != null && result is CourseModel) {
      _addCourseToList(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tab 0: Dasbor, Tab 1: Jadwal, Tab 2: Kursus, Tab 3: Profil
    final pages = [
      DosenDashboardScreen(
        onAddCourse: _navigateToAddCourse,
        courses: _courses,
        isLoading: _isLoading,
        onTapSchedule: () => _selectTab(1),
        onTapCourses: () => _selectTab(2),
        onRefresh: _loadCourses,
      ),
      if (_visitedTabs.contains(1))
        DosenScheduleScreen(
          courses: _courses,
          isLoading: _isLoading,
        )
      else
        const SizedBox.shrink(),
      if (_visitedTabs.contains(2))
        DosenCoursesScreen(
          courses: _courses,
          isLoading: _isLoading,
          onCourseAdded: _addCourseToList,
          onRefresh: _loadCourses,
        )
      else
        const SizedBox.shrink(),
      if (_visitedTabs.contains(3))
        DosenProfileScreen(courses: _courses)
      else
        const SizedBox.shrink(),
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
        floatingActionButton: null,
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
