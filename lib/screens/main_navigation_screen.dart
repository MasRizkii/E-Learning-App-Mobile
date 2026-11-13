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
import '../widgets/common/app_top_bar.dart';
import '../widgets/common/status_badge.dart';
import 'courses/explore_courses_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';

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
    await AuthService.instance.currentProfile();
    if (SupabaseConfig.client == null) return;
    try {
      final enrolled = enrollmentsOverride != null
          ? await DatabaseService.instance.resolveEnrolledCourses(enrollmentsOverride)
          : await DatabaseService.instance.fetchMyEnrolledCourses();
      if (mounted) {
        setState(() {
          _courses = enrolled;
        });
      }
    } catch (_) {}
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
    if (SupabaseConfig.client == null) {
      return ScheduleModel.dummyToday;
    }
    final todayDay = _todayIndonesianDay();
    final todayCourses = _courses.where(
      (c) => c.scheduleDay.toLowerCase() == todayDay.toLowerCase(),
    );
    return todayCourses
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
        ),
        if (_visitedTabs.contains(1))
          _StudentScheduleScreen(courses: _courses)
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

class _StudentScheduleScreen extends StatefulWidget {
  final List<CourseModel> courses;
  const _StudentScheduleScreen({this.courses = const []});

  @override
  State<_StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends State<_StudentScheduleScreen> {
  int _selectedDayIndex = 1; // Default Selasa (index 1)

  final List<String> _days = const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  List<Map<String, dynamic>> _schedulesForSelectedDay() {
    if (SupabaseConfig.client == null) {
      return _dailySchedules[_selectedDayIndex] ?? [];
    }
    final selectedDay = _days[_selectedDayIndex].toLowerCase();
    return widget.courses
        .where((c) => c.scheduleDay.toLowerCase() == selectedDay)
        .map(
          (c) => <String, dynamic>{
            'title': c.title,
            'code': c.code,
            'time': c.scheduleClock,
            'room': c.room,
            'lecturer': c.lecturer,
            'sks': c.sks,
            'status': 'Terjadwal',
            'isCurrent': false,
          },
        )
        .toList();
  }

  final Map<int, List<Map<String, dynamic>>> _dailySchedules = {
    0: [
      {
        'title': 'Struktur Data & Algoritma Lanjut',
        'code': 'TIK1201W',
        'time': '08:00 - 10:30 WIB',
        'room': 'Lab Jaringan 2 • Gedung C',
        'lecturer': 'Siti Rahmawati, Ph.D',
        'sks': '3 SKS',
        'status': 'Selesai',
        'isCurrent': false,
      },
      {
        'title': 'Agama & Budi Pekerti',
        'code': 'UNW1001',
        'time': '13:00 - 14:40 WIB',
        'room': 'Ruang R.201 • Gedung A',
        'lecturer': 'Drs. H. Ahmad Fauzi, M.Ag',
        'sks': '2 SKS',
        'status': 'Selesai',
        'isCurrent': false,
      },
    ],
    1: [
      {
        'title': 'Fisika Lanjut & Komputasi',
        'code': 'FIS2101W',
        'time': '08:00 - 09:40 WIB',
        'room': 'Ruang R.302 • Gedung B',
        'lecturer': 'Prof. Ir. Hendra Prasetyo',
        'sks': '3 SKS',
        'status': 'Sedang Berlangsung',
        'isCurrent': true,
      },
      {
        'title': 'Metode Numerik',
        'code': 'TIK2610W',
        'time': '10:00 - 12:30 WIB',
        'room': 'Lab Komputasi 3 • Gedung C',
        'lecturer': 'Dr. Budi Utomo',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
      {
        'title': 'Kecerdasan Buatan & Jaringan Syaraf',
        'code': 'TIK3102W',
        'time': '13:30 - 15:10 WIB',
        'room': 'Ruang R.401 • Gedung B',
        'lecturer': 'Siti Rahmawati, Ph.D',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    2: [
      {
        'title': 'Desain Antarmuka Pengguna (UI/UX)',
        'code': 'DKV1204W',
        'time': '09:00 - 11:30 WIB',
        'room': 'Lab Multimedia • Gedung D',
        'lecturer': 'Anissa Larasati, M.Ds',
        'sks': '2 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    3: [
      {
        'title': 'Rekayasa Perangkat Lunak',
        'code': 'TIK2304',
        'time': '08:00 - 10:30 WIB',
        'room': 'Ruang R.305 • Gedung B',
        'lecturer': 'Dr. Budi Utomo',
        'sks': '3 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    4: [
      {
        'title': 'Etika Profesi & Hukum Siber',
        'code': 'TIK3201',
        'time': '08:30 - 10:10 WIB',
        'room': 'Auditorium Utama • Gedung A',
        'lecturer': 'M. Rizki, M.Kom',
        'sks': '2 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
    5: [
      {
        'title': 'Kegiatan Praktikum & Workshop Mandiri',
        'code': 'TIK-WORKSHOP',
        'time': '09:00 - 12:00 WIB',
        'room': 'Lab Komputasi Cloud',
        'lecturer': 'Tim Asisten Dosen',
        'sks': '1 SKS',
        'status': 'Akan Datang',
        'isCurrent': false,
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final todayList = _schedulesForSelectedDay();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppTopBar(
        title: 'Jadwal Kuliah',
        subtitle: 'Universitas Wahid Hasyim',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.spaceMd),

              // KRS Sync Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySubtle,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.sync_rounded, color: AppColors.primaryDark, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sinkronisasi KRS Otomatis', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('Jadwal kuliah aktif semester ganjil 2026/2027 terhubung ke SIKADU UNWAHAS.', style: AppTypography.bodySm),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Days Horizontal Selector
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _days.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = _selectedDayIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDayIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surface,
                          borderRadius: AppDimensions.roundedFull,
                          boxShadow: isSelected
                              ? const [
                                  BoxShadow(
                                    color: Color(0x2056C596),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            _days[index],
                            style: AppTypography.labelSm.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: AppDimensions.spaceLg),

              // Section Title with Count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jadwal ${_days[_selectedDayIndex]}',
                    style: AppTypography.h2.copyWith(fontSize: 18),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Text(
                      '${todayList.length} Kelas',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.spaceMd),

              if (todayList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                  ),
                  child: Text('Tidak ada jadwal perkuliahan di hari ini.', style: AppTypography.bodySm),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: todayList.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMd),
                  itemBuilder: (context, index) {
                    final item = todayList[index];
                    final isCurrent = item['isCurrent'] as bool? ?? false;
                    final status = item['status'] as String? ?? '';
                    final isUpcoming = status == 'Akan Datang';
                    final isDone = status == 'Selesai';
                    final isGreenCard = isCurrent || isUpcoming;

                    return Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: isGreenCard ? AppColors.background : AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(
                          color: isGreenCard ? AppColors.primary : AppColors.border,
                          width: isGreenCard ? 1.5 : 1.0,
                        ),
                        boxShadow: isGreenCard
                            ? const [
                                BoxShadow(
                                  color: Color(0x1056C596),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isGreenCard ? AppColors.primarySubtle : AppColors.surfaceSunken,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isGreenCard) ...[
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                    ],
                                    Text(
                                      item['time'] as String,
                                      style: AppTypography.labelSm.copyWith(
                                        color: isGreenCard ? AppColors.primaryDark : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isDone)
                                const StatusBadge(
                                  label: 'Selesai',
                                  variant: BadgeVariant.success,
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item['title'] as String,
                            style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(item['room'] as String, style: AppTypography.bodySm.copyWith(fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(item['lecturer'] as String, style: AppTypography.bodySm.copyWith(fontSize: 12)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppDimensions.roundedFull,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  item['sks'] as String,
                                  style: AppTypography.labelSm.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
