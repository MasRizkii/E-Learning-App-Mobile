import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/models/syllabus_model.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/courses/course_detail_screen.dart';
import '../../screens/courses/explore_courses_screen.dart';
import '../../screens/dosen/create_course_screen.dart';
import '../../screens/dosen/create_material_screen.dart';
import '../../screens/dosen/dosen_course_detail_screen.dart';
import '../../screens/dosen/dosen_dashboard_screen.dart';
import '../../screens/dosen/dosen_home_screen.dart';
import '../../screens/dosen/dosen_profile_screen.dart';
import '../../screens/dosen/dosen_schedule_screen.dart';
import '../../screens/main_navigation_screen.dart';
import '../../screens/materials/material_detail_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/notifications_screen.dart';
import '../../screens/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Route Name Constants
  static const String splash = '/';
  static const String login = '/login';
  static const String mainNavigation = '/main';
  static const String exploreCourses = '/explore-courses';
  static const String courseDetail = '/course-detail';
  static const String materialDetail = '/material-detail';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';

  // Dosen CMS Routes
  static const String dosenHome = '/dosen';
  static const String dosenDashboard = '/dosen/dashboard';
  static const String dosenCourses = '/dosen/courses';
  static const String dosenSchedule = '/dosen/schedule';
  static const String dosenProfile = '/dosen/profile';
  static const String createCourse = '/dosen/create-course';
  static const String dosenCourseDetail = '/dosen/course-detail';
  static const String createMaterial = '/dosen/create-material';

  // Centralized Route Generator with iOS Transitions
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
      case '/splash':
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );

      case login:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );

      case mainNavigation:
        final initialIndex = settings.arguments as int? ?? 0;
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => MainNavigationScreen(initialIndex: initialIndex),
        );

      case exploreCourses:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const ExploreCoursesScreen(),
        );

      case courseDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => CourseDetailScreen(
            courseName: args?['courseName'] ?? 'Metode Numerik',
            courseCode: args?['courseCode'] ?? 'TIK2610W',
            lecturerName: args?['lecturerName'] ?? 'Dr. Budi Utomo',
          ),
        );

      case materialDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => MaterialDetailScreen(
            courseTitle: args?['courseTitle'] ?? 'Metode Numerik',
            courseCode: args?['courseCode'] ?? 'TIK2610W',
            weekLabel: args?['weekLabel'] ?? 'Minggu 2 • 14 Sep 2026',
            topicTitle: args?['topicTitle'] ?? 'Akar Persamaan Non-Linear',
          ),
        );

      case editProfile:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const EditProfileScreen(),
        );

      case notifications:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const NotificationsScreen(),
        );

      case dosenHome:
        final initialIndex = settings.arguments as int? ?? 0;
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => DosenHomeScreen(initialIndex: initialIndex),
        );

      case dosenDashboard:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const DosenHomeScreen(initialIndex: 0),
        );

      case dosenSchedule:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const DosenHomeScreen(initialIndex: 1),
        );

      case dosenCourses:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const DosenHomeScreen(initialIndex: 2),
        );

      case dosenProfile:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const DosenHomeScreen(initialIndex: 3),
        );

      case createCourse:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => const CreateCourseScreen(),
        );

      case dosenCourseDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => DosenCourseDetailScreen(
            courseName: args['courseName'] ?? 'Mata Kuliah',
            courseCode: args['courseCode'] ?? 'KODE',
            sks: args['sks'] ?? '3 SKS',
            imageUrl: args['imageUrl'] ?? 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900&auto=format&fit=crop&q=80',
          ),
        );

      case createMaterial:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => CreateMaterialScreen(
            courseName: args['courseName'] ?? 'Mata Kuliah',
            courseCode: args['courseCode'] ?? 'KODE',
            existingSyllabus: args['existingSyllabus'] as SyllabusModel?,
          ),
        );

      default:
        return CupertinoPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
            body: Center(
              child: Text('Rute tidak terdaftar: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
