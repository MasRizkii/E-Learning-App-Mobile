import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elearning_kampus/core/routes/app_routes.dart';
import 'package:elearning_kampus/core/theme/theme.dart';
import 'package:elearning_kampus/screens/auth/login_screen.dart';
import 'package:elearning_kampus/screens/home/home_screen.dart';
import 'package:elearning_kampus/screens/courses/course_detail_screen.dart';
import 'package:elearning_kampus/screens/courses/explore_courses_screen.dart';
import 'package:elearning_kampus/screens/materials/material_detail_screen.dart';
import 'package:elearning_kampus/screens/profile/profile_screen.dart';
import 'package:elearning_kampus/screens/profile/edit_profile_screen.dart';
import 'package:elearning_kampus/screens/profile/notifications_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_home_screen.dart';
import 'package:elearning_kampus/screens/dosen/create_course_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_course_detail_screen.dart';
import 'package:elearning_kampus/screens/dosen/create_material_screen.dart';
import 'package:elearning_kampus/screens/main_navigation_screen.dart';
import 'package:elearning_kampus/screens/splash/splash_screen.dart';
import 'package:elearning_kampus/widgets/common/home_skeleton.dart';

void main() {
  testWidgets('LoginScreen renders fields, CTA, and Dev Quick Login buttons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );

    expect(find.text('Log in to Learning Campus'), findsOneWidget);
    expect(find.text('NIM atau Email Kampus'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Dev: Login Mahasiswa'), findsOneWidget);
    expect(find.text('Dev: Login Dosen'), findsOneWidget);
  });

  testWidgets('Dev Quick Login Mahasiswa navigates to student screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    await tester.ensureVisible(find.text('Dev: Login Mahasiswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dev: Login Mahasiswa'));
    await tester.pumpAndSettle();
    expect(find.text('Arya Pratama 👋'), findsOneWidget);
  });

  testWidgets('Dev Quick Login Dosen navigates to dosen screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    await tester.ensureVisible(find.text('Dev: Login Dosen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dev: Login Dosen'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Budi Utomo 👋'), findsOneWidget);
    expect(find.text('Dasbor Pengajar'), findsOneWidget);
  });

  testWidgets('ExploreCoursesScreen filters and enrollment popup works', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ExploreCoursesScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Eksplorasi Kursus'), findsOneWidget);
    expect(find.text('Metode Numerik'), findsOneWidget);

    // Tap a course
    await tester.tap(find.text('Metode Numerik'));
    await tester.pumpAndSettle();

    // Verify modal bottom sheet appears
    expect(find.text('Pendaftaran Kursus'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsOneWidget);

    // Type password and enroll
    await tester.enterText(find.byType(TextField).last, 'PASS123');
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Kursus berhasil ditambahkan!'), findsOneWidget);
  });

  testWidgets('EditProfileScreen renders form fields and save button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const EditProfileScreen(),
      ),
    );

    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Nomor Induk Mahasiswa (NIM)'), findsOneWidget);
    expect(find.text('Email Kampus'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
  });

  testWidgets('NotificationsScreen renders items and filter chips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const NotificationsScreen(),
      ),
    );

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Tandai Dibaca'), findsOneWidget);
    expect(find.text('Tugas Telah Dinilai'), findsOneWidget);
    expect(find.text('Materi Baru Tersedia'), findsOneWidget);

    // Tap Tandai Dibaca
    await tester.tap(find.text('Tandai Dibaca'));
    await tester.pumpAndSettle();
    expect(find.text('Semua notifikasi telah ditandai sebagai dibaca.'), findsOneWidget);
  });

  testWidgets('Dosen screens render and manage syllabus', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DosenHomeScreen(),
      ),
    );

    expect(find.text('Dr. Budi Utomo 👋'), findsOneWidget);
    expect(find.text('Dasbor Pengajar'), findsOneWidget);

    // Open CreateCourseScreen
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CreateCourseScreen(),
      ),
    );
    expect(find.text('Buat Mata Kuliah Baru'), findsOneWidget);
    expect(find.text('Kode Mata Kuliah / ID Prodi'), findsOneWidget);

    // Open DosenCourseDetailScreen
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DosenCourseDetailScreen(
          courseName: 'Metode Numerik',
          courseCode: 'TIK2610W',
        ),
      ),
    );
    expect(find.text('Kelola Silabus Mingguan'), findsOneWidget);
    expect(find.text('Tambah Materi'), findsWidgets);

    // Open CreateMaterialScreen
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CreateMaterialScreen(
          courseName: 'Metode Numerik',
          courseCode: 'TIK2610W',
        ),
      ),
    );
    expect(find.text('Tambah Materi Mingguan'), findsOneWidget);
    expect(find.text('Wajibkan Pengumpulan Tugas'), findsOneWidget);
  });

  testWidgets('HomeScreen renders greeting and schedule cards', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );

    expect(find.text('Arya Pratama 👋'), findsOneWidget);
    expect(find.text('Jadwal Hari Ini'), findsOneWidget);
    expect(find.text('Kursus Saya'), findsOneWidget);
    expect(find.text('Fisika Lanjut & Komputasi'), findsWidgets);
  });

  testWidgets('CourseDetailScreen renders syllabus weeks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CourseDetailScreen(),
      ),
    );

    expect(find.text('Metode Numerik'), findsOneWidget);
    expect(find.text('Dr. Budi Utomo'), findsOneWidget);
    expect(find.text('Materi Perkuliahan'), findsOneWidget);
    expect(find.text('Pengenalan Metode Numerik'), findsOneWidget);
  });

  testWidgets('MaterialDetailScreen renders dropzone and notes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MaterialDetailScreen(),
      ),
    );

    expect(find.text('Akar Persamaan Non-Linear'), findsOneWidget);
    expect(find.text('Pengumpulan Tugas'), findsOneWidget);
    expect(find.text('Unggah Berkas'), findsOneWidget);
    expect(find.text('Kirim Tugas'), findsOneWidget);
  });

  testWidgets('ProfileScreen renders student info and stat bento', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ProfileScreen(),
      ),
    );

    expect(find.text('Jordan Pratama'), findsOneWidget);
    expect(find.text('Teknik Informatika'), findsOneWidget);
    expect(find.text('Mata Kuliah Aktif'), findsOneWidget);
    expect(find.text('Tugas Selesai'), findsOneWidget);
    expect(find.text('Keluar dari Akun'), findsOneWidget);
  });

  testWidgets('MainNavigationScreen tabs switch smoothly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainNavigationScreen(),
      ),
    );

    expect(find.text('Arya Pratama 👋'), findsOneWidget);

    // Tap Kursus Tab
    await tester.tap(find.text('Kursus'));
    await tester.pumpAndSettle();
    expect(find.text('Eksplorasi Kursus'), findsOneWidget);
    expect(find.text('Metode Numerik'), findsOneWidget);

    // Tap back button in Kursus tab to return to Home
    await tester.tap(find.byTooltip('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Arya Pratama 👋'), findsOneWidget);

    // Tap Profil Tab
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Jordan Pratama'), findsOneWidget);
  });

  testWidgets('SplashScreen displays brand and timer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('E-Learning Kampus'), findsOneWidget);
    expect(find.text('Portal Akademik & Pembelajaran Digital'), findsOneWidget);
    expect(find.text('Memuat sistem...'), findsOneWidget);
  });

  testWidgets('HomeSkeleton renders layout placeholders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: HomeSkeleton()),
      ),
    );

    expect(find.byType(HomeSkeleton), findsOneWidget);
    expect(find.byType(SkeletonBox), findsWidgets);
  });
}
