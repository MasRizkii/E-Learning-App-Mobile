import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:elearning_kampus/core/routes/app_routes.dart';
import 'package:elearning_kampus/core/theme/theme.dart';
import 'package:elearning_kampus/screens/auth/login_screen.dart';
import 'package:elearning_kampus/screens/home/home_screen.dart';
import 'package:elearning_kampus/screens/courses/course_detail_screen.dart';
import 'package:elearning_kampus/screens/courses/explore_courses_screen.dart';
import 'package:elearning_kampus/widgets/course/course_enroll_bottom_sheet.dart';
import 'package:elearning_kampus/screens/materials/material_detail_screen.dart';
import 'package:elearning_kampus/screens/profile/profile_screen.dart';
import 'package:elearning_kampus/screens/profile/edit_profile_screen.dart';
import 'package:elearning_kampus/screens/profile/notifications_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_home_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_courses_screen.dart';
import 'package:elearning_kampus/screens/dosen/create_course_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_course_detail_screen.dart';
import 'package:elearning_kampus/screens/dosen/create_material_screen.dart';
import 'package:elearning_kampus/screens/dosen/create_assignment_screen.dart';
import 'package:elearning_kampus/screens/main_navigation_screen.dart';
import 'package:elearning_kampus/screens/splash/splash_screen.dart';
import 'package:elearning_kampus/screens/chatbot/chatbot_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_submissions_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_schedule_screen.dart';
import 'package:elearning_kampus/screens/dosen/dosen_profile_screen.dart';
import 'package:elearning_kampus/widgets/profile/profile_stat_card.dart';
import 'package:elearning_kampus/core/services/chatbot_service.dart';
import 'package:elearning_kampus/core/services/database_service.dart';
import 'package:elearning_kampus/core/models/chat_message_model.dart';
import 'package:elearning_kampus/core/models/course_enrollment_model.dart';
import 'package:elearning_kampus/core/models/course_material_model.dart';
import 'package:elearning_kampus/core/models/course_model.dart';
import 'package:elearning_kampus/core/models/submission_model.dart';
import 'package:elearning_kampus/core/models/syllabus_model.dart';
import 'package:elearning_kampus/core/models/user_model.dart';
import 'package:elearning_kampus/widgets/common/home_skeleton.dart';

class _FakeChatbotService extends ChatbotService {
  @override
  Future<String> sendMessage({
    required String prompt,
    List<ChatMessage> history = const [],
    String? customSystemPrompt,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return 'Halo! Ini tanggapan simulasi AI untuk: $prompt';
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LoginScreen renders fields and CTA', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );

    expect(find.text('E-Learning Kampus'), findsOneWidget);
    expect(find.text('NIM atau Email Kampus'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('ExploreCoursesScreen renders catalogue controls', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ExploreCoursesScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Eksplorasi Kursus'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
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
        home: const NotificationsScreen(enableAnimation: false),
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
    expect(find.text('Buat Kursus Baru'), findsOneWidget);
    expect(find.text('Kode Program Studi'), findsOneWidget);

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
    expect(find.text('Tambah Tugas'), findsOneWidget);
    expect(find.text('Nilai Tugas'), findsOneWidget);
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
    expect(find.text('Tambah Materi'), findsOneWidget);
    expect(find.text('Wajibkan Pengumpulan Tugas'), findsNothing);

    // Open CreateAssignmentScreen
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CreateAssignmentScreen(
          courseName: 'Metode Numerik',
          courseCode: 'TIK2610W',
        ),
      ),
    );
    expect(find.text('Tambah Tugas Baru'), findsOneWidget);
    expect(find.text('Publikasikan Tugas'), findsOneWidget);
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

  testWidgets('MaterialDetailScreen locks form and shows note when submitted', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MaterialDetailScreen(initialSubmitted: true),
      ),
    );

    expect(find.text('Tugas sudah dikumpulkan'), findsWidgets);
    expect(find.textContaining('Form pengisian tugas tidak dapat diisi lagi'), findsOneWidget);
    expect(find.text('Berkas Telah Diunggah'), findsOneWidget);
  });

  testWidgets('ProfileScreen renders student info and stat bento', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ProfileScreen(),
      ),
    );

    expect(find.text('Jordan Pratama'), findsOneWidget);
    expect(find.text('NIM: TIK2023001'), findsOneWidget);
    expect(find.text('jordan@universitas.ac.id'), findsOneWidget);
    expect(find.text('Teknik Informatika'), findsOneWidget);
    expect(find.text('Total KRS'), findsOneWidget);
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
    expect(find.text('Universitas Wahid Hasyim • Semarang'), findsOneWidget);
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

  testWidgets('ChatbotScreen renders UI, handles sending message, and resets chat', (tester) async {
    final fakeService = _FakeChatbotService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ChatbotScreen(chatbotService: fakeService),
      ),
    );

    // Initial greeting
    expect(find.text('Asisten AI UNWAHAS'), findsOneWidget);
    expect(find.textContaining('Ada materi perkuliahan, silabus'), findsOneWidget);
    expect(find.text('Jelaskan konsep Metode Numerik'), findsOneWidget);

    // Tap quick prompt
    await tester.tap(find.text('Jelaskan konsep Metode Numerik'));
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Asisten AI sedang berpikir...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ini tanggapan simulasi AI untuk: Jelaskan konsep Metode Numerik'), findsOneWidget);

    // Type and send custom message
    await tester.enterText(find.byType(TextField), 'Kapan UAS semester genap?');
    await tester.tap(find.byTooltip('Kirim Pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Kapan UAS semester genap?'), findsOneWidget);
    expect(find.textContaining('Ini tanggapan simulasi AI untuk: Kapan UAS semester genap?'), findsOneWidget);

    // Reset chat
    await tester.tap(find.byTooltip('Mulai Ulang Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Bersihkan Percakapan?'), findsOneWidget);

    await tester.tap(find.text('Mulai Ulang'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sesi percakapan baru dimulai'), findsOneWidget);
  });

  testWidgets('ChatbotScreen in Dosen mode renders Dosen persona and suggestions', (tester) async {
    final fakeService = _FakeChatbotService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ChatbotScreen(isDosen: true, chatbotService: fakeService),
      ),
    );

    expect(find.text('Asisten AI Dosen UNWAHAS'), findsOneWidget);
    expect(find.textContaining('Konsultan Akademik & RPS'), findsOneWidget);
    expect(find.textContaining('Halo Bapak/Ibu Dosen!'), findsOneWidget);
    expect(find.text('Buat kisi-kisi soal UTS Metode Numerik'), findsOneWidget);

    // Tap quick prompt
    await tester.tap(find.text('Buat kisi-kisi soal UTS Metode Numerik'));
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Asisten AI sedang berpikir...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ini tanggapan simulasi AI untuk: Buat kisi-kisi soal UTS Metode Numerik'), findsOneWidget);
  });

  testWidgets('DosenSubmissionsScreen renders submissions, filters, and saves grade', (tester) async {
    DatabaseService.instance.resetToDefault();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DosenSubmissionsScreen(
          courseCode: 'TIK2610W',
          courseName: 'Metode Numerik',
        ),
      ),
    );

    expect(find.text('Penilaian Tugas'), findsOneWidget);
    expect(find.text('Metode Numerik'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Perlu Dinilai'), findsWidgets);
    expect(find.text('Arya Pratama'), findsOneWidget);

    // Filter to Perlu Dinilai
    await tester.tap(find.text('Perlu Dinilai').first);
    await tester.pumpAndSettle();

    // Tap 'Beri Nilai Tugas' on Arya Pratama
    await tester.tap(find.text('Beri Nilai Tugas').first);
    await tester.pumpAndSettle();

    // Verify modal bottom sheet
    expect(find.text('Penilaian Tugas Mahasiswa'), findsOneWidget);
    expect(find.text('Nilai Tugas (Skala 0 - 100)'), findsOneWidget);

    // Tap quick score chip '90'
    await tester.tap(find.text('90'));
    await tester.pumpAndSettle();

    // Submit grade
    await tester.tap(find.text('Simpan & Kirim Nilai'));
    await tester.pumpAndSettle();

    expect(find.textContaining('berhasil disimpan secara realtime'), findsOneWidget);
  });

  test('DatabaseService reactive submission and grading stream works', () async {
    final db = DatabaseService.instance;
    db.resetToDefault();

    final initialPending = db.getPendingCount(courseCode: 'TIK2610W');
    expect(initialPending, greaterThanOrEqualTo(1));

    // Submit a new task
    final testSub = SubmissionModel(
      id: 'test_sub_999',
      materialId: 'mat_002',
      studentId: 'std_test',
      studentName: 'Budi Test',
      studentNim: '220101999',
      fileUrl: 'https://storage.googleapis.com/test.pdf',
      fileName: 'Tugas_Budi.pdf',
      courseCode: 'TIK2610W',
      createdAt: DateTime.now(),
    );
    await db.submitAssignment(testSub);

    expect(db.getPendingCount(courseCode: 'TIK2610W'), initialPending + 1);

    // Grade the task
    await db.gradeSubmission(
      submissionId: 'test_sub_999',
      grade: 95.0,
      feedback: 'Kerja bagus!',
    );

    final gradedSub = db.currentSubmissions.firstWhere((s) => s.id == 'test_sub_999');
    expect(gradedSub.isGraded, true);
    expect(gradedSub.grade, 95.0);
    expect(gradedSub.feedback, 'Kerja bagus!');
  });

  testWidgets('ExploreCoursesScreen renders prodi-style cards, filters, and modal enrollment', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ExploreCoursesScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi Kursus'), findsOneWidget);
    expect(find.text('Katalog Mata Kuliah'), findsOneWidget);
    expect(find.text('Ganjil 2026/2027'), findsOneWidget);
    expect(find.text('Teknik Informatika'), findsWidgets);
    expect(find.text('Metode Numerik'), findsOneWidget);
    expect(find.text('Ambil Kursus'), findsWidgets);
    // Dummy courses have requiresEnrollment == false, so no lock badge appears.
    expect(find.text('Butuh Kunci'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Kecerdasan Buatan'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Kecerdasan Buatan'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Teknik Mesin'));
    await tester.pumpAndSettle();
    expect(find.text('Fisika Lanjut & Komputasi'), findsOneWidget);
    expect(find.text('Metode Numerik'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Teknik Informatika'));
    await tester.pumpAndSettle();
    expect(find.text('Metode Numerik'), findsOneWidget);

    // Tap a course card CTA to open enrollment modal
    await tester.tap(find.text('Ambil Kursus').first);
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran Kursus Prodi'), findsOneWidget);
    expect(find.text('Daftar Kursus'), findsOneWidget);

    await tester.tap(find.text('Daftar Kursus'));
    await tester.pumpAndSettle();

    expect(find.text('Berhasil Mendaftar Kursus'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();

    // Enrolled card switches to Sudah Diambil and alerts on tap
    expect(find.text('Sudah Diambil'), findsWidgets);
    await tester.tap(find.text('Sudah Diambil').first);
    await tester.pumpAndSettle();
    expect(find.text('Kursus Sudah Diambil'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('DosenCoursesScreen renders single prominent add card, navbar has no add button, and navigates to CreateCourseScreen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DosenCoursesScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    // Verify header title exists but navbar has no add button icon
    expect(find.text('Mata Kuliah Diampu'), findsOneWidget);
    expect(find.byTooltip('Tambah Mata Kuliah Baru'), findsNothing);

    // Verify prominent card exists on the page
    expect(find.text('Tambah Mata Kuliah Baru'), findsWidgets);
    expect(find.text('Buka kelas baru, kelola silabus & mahasiswa'), findsOneWidget);

    // Ensure visible and tap the prominent card
    await tester.ensureVisible(find.text('Tambah Mata Kuliah Baru').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Mata Kuliah Baru').first);
    await tester.pumpAndSettle();

    // Verify redirected to CreateCourseScreen
    expect(find.text('Buat Kursus Baru'), findsOneWidget);
    expect(find.text('Kode Program Studi'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen displays unique syllabus per course and marks submitted assignments as Selesai', (tester) async {
    // Reset database to clean state
    DatabaseService.instance.resetToDefault();

    // 1. Check AI course syllabus
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CourseDetailScreen(
          courseName: 'Kecerdasan Buatan & Jaringan Syaraf',
          courseCode: 'TIK3102W',
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Pengantar AI & Agent Cerdas'), findsOneWidget);
    expect(find.text('Algoritma Pencarian Heuristik & A*'), findsOneWidget);
    expect(find.text('Machine Learning & Klasifikasi Terbimbing'), findsOneWidget);

    // 2. Check UI/UX course syllabus
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CourseDetailScreen(
          courseName: 'Desain Antarmuka & Pengalaman Pengguna (UI/UX)',
          courseCode: 'DKV1204W',
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Prinsip Heuristik Nielsen & Fondasi UI'), findsOneWidget);
    expect(find.text('User Persona & Empathy Mapping'), findsOneWidget);
    expect(find.text('Tugas Aktif'), findsOneWidget);

    // 3. Mark assignment submitted in DatabaseService
    DatabaseService.instance.markAssignmentSubmitted(
      courseCode: 'DKV1204W',
      topicTitle: 'User Persona & Empathy Mapping',
      weekLabel: 'Minggu 2 • 16 Sep 2026',
    );

    // Rebuild screen and check badge changes from "Tugas Aktif" to "Selesai"
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CourseDetailScreen(
          key: ValueKey('dkv_after_submitted'),
          courseName: 'Desain Antarmuka & Pengalaman Pengguna (UI/UX)',
          courseCode: 'DKV1204W',
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Tugas Aktif'), findsNothing);
    expect(find.text('Selesai'), findsNWidgets(2)); // Week 1 (completed) + Week 2 (submitted)
    expect(find.text('2 / 5 Selesai'), findsOneWidget);
  });

  testWidgets('MaterialDetailScreen displays contextual materials and maintains form lock upon reopening', (tester) async {
    // Check dynamic materials for AI course
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MaterialDetailScreen(
          courseTitle: 'Kecerdasan Buatan & Jaringan Syaraf',
          courseCode: 'TIK3102W',
          weekLabel: 'Minggu 2',
          topicTitle: 'Algoritma Pencarian',
          initialSubmitted: false,
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Tugas_TIK3102W_Algoritma_Pencarian.pdf'), findsOneWidget);
    expect(find.text('Slide_Materi_TIK3102W_Algoritma_Pencarian.pdf'), findsOneWidget);
    expect(find.textContaining('dataset training dan lembar soal tugas'), findsOneWidget);

    // Mark submitted and reopen screen with new key to ensure fresh initialization check
    DatabaseService.instance.markAssignmentSubmitted(
      courseCode: 'TIK3102W',
      topicTitle: 'Algoritma Pencarian',
      weekLabel: 'Minggu 2',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MaterialDetailScreen(
          key: ValueKey('aikursus_reopen_submitted'),
          courseTitle: 'Kecerdasan Buatan & Jaringan Syaraf',
          courseCode: 'TIK3102W',
          weekLabel: 'Minggu 2',
          topicTitle: 'Algoritma Pencarian',
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas sudah dikumpulkan'), findsWidgets);
    expect(find.textContaining('Form pengisian tugas tidak dapat diisi lagi'), findsOneWidget);
  });

  testWidgets('DosenScheduleScreen renders days selector (Senin - Sabtu) without calendar dates', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: DosenScheduleScreen()),
      ),
    );

    expect(find.text('Jadwal Mengajar'), findsOneWidget);
    expect(find.text('Senin'), findsOneWidget);
    expect(find.text('Selasa'), findsOneWidget);
    expect(find.text('Rabu'), findsOneWidget);
    expect(find.text('Kamis'), findsOneWidget);
    expect(find.text('Jumat'), findsOneWidget);
    expect(find.text('Sabtu'), findsOneWidget);

    // A lecturer without server-side courses must not receive a dummy schedule.
    expect(find.text('Tidak ada jadwal di hari Selasa'), findsOneWidget);

    // Tap Rabu day tab
    await tester.tap(find.text('Rabu'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada jadwal di hari Rabu'), findsOneWidget);
  });

  testWidgets('NotificationsScreen marks an opened notification as read persistently', (tester) async {
    DatabaseService.instance.resetToDefault();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const NotificationsScreen(enableAnimation: false),
      ),
    );

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.textContaining('ALERT • BELUM DIBUKA'), findsNothing);

    // Tap first unread notification
    await tester.tap(find.text('Tugas Telah Dinilai'));
    await tester.pumpAndSettle();

    // Verify persisted in DatabaseService
    expect(DatabaseService.instance.isNotificationRead('notif_001'), isTrue);
  });

  test('Models map Supabase payloads and conversions accurately', () {
    final user = UserModel.fromJson({
      'id': 'usr_01',
      'nim': '220101019',
      'email': 'arya@student.unwahas.ac.id',
      'role': 'mahasiswa',
      'nama_lengkap': 'Arya Pratama',
      'program_studi': 'Teknik Informatika',
      'semester': 4,
    });
    expect(user.identifierId, '220101019');
    expect(user.programStudi, 'Teknik Informatika');
    expect(user.initials, 'AP');
    expect(user.isMahasiswa, isTrue);

    final course = CourseModel.fromJson({
      'id': 'crs_01',
      'kode_mk': 'TIK3201W',
      'nama_mk': 'Rekayasa Perangkat Lunak',
      'sks': 3,
      'jadwal_hari': 'Selasa',
      'jadwal_jam': '10:00 - 12:30 WIB',
      'lecturer_name': 'Dr. Budi Utomo',
      'ruang': 'Lab TI-2',
      'program_studi': 'Teknik Informatika',
      'kuota_terisi': 37,
      'kuota_maks': 45,
    });
    expect(course.courseCode, 'TIK3201W');
    expect(course.scheduleDay, 'Selasa');
    expect(course.scheduleClock, '10:00 - 12:30 WIB');
    expect(course.room, 'Lab TI-2');
    expect(course.studentCount, 37);
    expect(course.capacity, 45);

    final enrollment = CourseEnrollmentModel.fromJson({
      'id': 'enr_01',
      'course_id': 'crs_01',
      'course_code': 'tik3201w',
      'student_id': 'usr_01',
      'enrolled_at': '2026-11-11T08:00:00Z',
    });
    expect(enrollment.courseCode, 'TIK3201W');
    expect(enrollment.enrolledAt, isNotNull);

    final material = const CourseMaterialModel(
      id: 'TIK3201W_week_2',
      courseId: 'TIK3201W',
      weekNumber: 2,
      title: 'Requirement Engineering',
      date: '14 Sep 2026',
      description: 'Analisis kebutuhan sistem',
      hasAssignment: true,
      deadline: '21 Sep 2026',
      status: SyllabusStatus.active,
    );
    final syllabus = material.toSyllabusModel();
    expect(syllabus.weekNumber, 2);
    expect(syllabus.title, 'Requirement Engineering');
    expect(syllabus.status, SyllabusStatus.active);
  });

  test('DatabaseService tracks materialId submission status, enrollments, and material deletion', () async {
    final db = DatabaseService.instance;
    db.resetToDefault();

    // Demo seed submissions belong to lecturer queue, not current student lock state
    expect(
      db.isAssignmentSubmitted(
        courseCode: 'TIK2610W',
        topicTitle: 'Akar Persamaan Non-Linear',
        materialId: 'TIK2610W_week_2',
      ),
      isFalse,
    );

    await db.submitAssignment(
      SubmissionModel(
        id: 'sub_week2_test',
        materialId: 'TIK2610W_week_2',
        studentId: 'std_01',
        studentName: 'Arya Pratama',
        studentNim: '220101019',
        fileUrl: 'storage:assignment-submissions:u1/TIK2610W/sub_week2_test.pdf',
        fileName: 'Tugas2.pdf',
        courseCode: 'TIK2610W',
        weekLabel: 'Minggu 2 • Akar Persamaan Non-Linear',
        createdAt: DateTime.now(),
      ),
    );

    expect(
      db.isAssignmentSubmitted(
        courseCode: 'TIK2610W',
        materialId: 'TIK2610W_week_2',
      ),
      isTrue,
    );
    expect(
      db.isAssignmentSubmitted(
        courseCode: 'TIK2610W',
        materialId: 'TIK2610W_week_3',
      ),
      isFalse,
    );

    await db.enrollInCourse(courseCode: 'TIK3102W');
    expect(db.isEnrolledInCourse('TIK3102W'), isTrue);

    await db.saveCourseMaterial(
      courseCode: 'TIK3102W',
      material: const SyllabusModel(
        weekNumber: 6,
        date: '19 Okt 2026',
        title: 'Evaluasi Model',
        description: 'Metrik akurasi & F1-score',
        status: SyllabusStatus.active,
      ),
    );
    expect(
      db.getSyllabusForCourse('TIK3102W').any((m) => m.weekNumber == 6),
      isTrue,
    );

    await db.deleteCourseMaterial(courseCode: 'TIK3102W', weekNumber: 6);
    expect(
      db.getSyllabusForCourse('TIK3102W').any((m) => m.weekNumber == 6),
      isFalse,
    );

    db.resetToDefault();
  });

  testWidgets('DosenCourseDetailScreen and DosenScheduleScreen render dynamic room and student count', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DosenCourseDetailScreen(
          courseName: 'Rekayasa Perangkat Lunak',
          courseCode: 'TIK3201W',
          studentCount: 37,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('37 Mahasiswa'), findsOneWidget);
    expect(find.text('Tambah Materi'), findsWidgets);
    expect(find.text('Nilai Tugas'), findsOneWidget);
    expect(find.text('Tambah Tugas'), findsOneWidget);

    final courses = [
      const CourseModel(
        id: 'crs_3201',
        courseCode: 'TIK3201W',
        name: 'Rekayasa Perangkat Lunak',
        imageUrl: '',
        scheduleTime: 'Selasa, 10:00 - 12:30 WIB',
        room: 'Lab TI-2',
        studentCount: 37,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: DosenScheduleScreen(courses: courses)),
      ),
    );

    expect(find.text('Rekayasa Perangkat Lunak'), findsOneWidget);
    expect(find.text('Lab TI-2'), findsOneWidget);
    expect(find.text('37 Mahasiswa'), findsOneWidget);
  });

  test('CourseModel resolves creator lecturer name and validates PNG/JPG/JPEG headers', () {
    final fromCol = CourseModel.fromJson({
      'id': 'c1',
      'course_code': 'TIK101',
      'name': 'Algoritma Pemrograman',
      'lecturer_name': 'Dr. Siti Aminah, M.Kom.',
    });
    expect(fromCol.lecturer, 'Dr. Siti Aminah, M.Kom.');

    final fromProfileJoin = CourseModel.fromJson({
      'id': 'c2',
      'course_code': 'TIK102',
      'name': 'Basis Data Lanjut',
      'profiles': {'nama_lengkap': 'Prof. Hendra Wijaya, M.T.'},
    });
    expect(fromProfileJoin.lecturer, 'Prof. Hendra Wijaya, M.T.');

    final validPng = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x01]);
    final validJpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
    final invalidBytes = Uint8List.fromList([0x00, 0x01, 0x02, 0x03]);

    expect(() => DatabaseService.validateCourseHeaderFile(validPng, 'header.png'), returnsNormally);
    expect(() => DatabaseService.validateCourseHeaderFile(validJpg, 'cover.JPEG'), returnsNormally);
    expect(() => DatabaseService.validateCourseHeaderFile(validPng, 'cover.webp'), throwsArgumentError);
    expect(() => DatabaseService.validateCourseHeaderFile(invalidBytes, 'palsu.png'), throwsArgumentError);

    expect(
      DatabaseService.isValidCourseHeaderUri('https://example.supabase.co/storage/v1/object/public/course-headers/a.jpg'),
      isTrue,
    );
    expect(DatabaseService.isValidCourseHeaderUri('data:image/png;base64,iVBORw0KGgo='), isTrue);
    expect(DatabaseService.isValidCourseHeaderUri('https://images.unsplash.com/photo-1516321318423'), isFalse);
  });

  testWidgets('DosenCourseDetailScreen opens Edit Kursus cleanly without controller crash and navigates to Tambah Materi', (tester) async {
    const samplePngUri =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const DosenCourseDetailScreen(
          courseName: 'Rekayasa Perangkat Lunak',
          courseCode: 'TIK3201W',
          imageUrl: samplePngUri,
          studentCount: 37,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Edit Kursus bottom sheet, attempt save (offline guard), and cancel without _dependents.isEmpty crash
    await tester.tap(find.byTooltip('Edit kursus'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Kursus & Silabus'), findsOneWidget);
    expect(find.text('Wajib PNG / JPG / JPEG'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Gagal Memperbarui Kursus'), findsOneWidget);
    expect(find.textContaining('Sesi dosen tidak ditemukan'), findsWidgets);

    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Batal'));
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Edit Kursus & Silabus'), findsNothing);

    // Tap Data Mahasiswa and verify navigation to DosenCourseStudentsScreen
    expect(find.text('Data Mahasiswa'), findsOneWidget);
    await tester.ensureVisible(find.text('Data Mahasiswa'));
    await tester.tap(find.text('Data Mahasiswa'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Mahasiswa Mengambil Kursus'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // Tap Tambah Materi and verify navigation to CreateMaterialScreen succeeds
    await tester.ensureVisible(find.text('Tambah Materi').first);
    await tester.tap(find.text('Tambah Materi').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Publikasikan Materi'), findsOneWidget);
  });

  test('CourseModel sksValue and ChatbotService local fallback work reliably', () async {
    const c1 = CourseModel(
      id: 'c1',
      courseCode: 'TIK2610S',
      name: 'App Mobile',
      sks: '2 SKS',
      imageUrl: 'https://example.com/a.png',
    );
    const c2 = CourseModel(
      id: 'c2',
      courseCode: 'TIK2610C',
      name: 'Metode Numerik',
      sks: '3 SKS',
      imageUrl: 'https://example.com/b.png',
    );
    final totalSks = [c1, c2].fold<int>(0, (sum, c) => sum + c.sksValue);
    expect(totalSks, 5);

    final reply = await ChatbotService.instance.sendMessage(
      prompt: 'Jelaskan konsep Metode Numerik',
    );
    expect(reply, contains('Metode Numerik'));

    final whoAreYouReply = await ChatbotService.instance.sendMessage(
      prompt: 'kamu siapa',
    );
    expect(whoAreYouReply, contains('Asisten AI Akademik Universitas Wahid Hasyim'));

    await expectLater(
      () => DatabaseService.instance.createCourse(
        code: 'tik2610w',
        title: 'Duplikat Metode Numerik',
        sks: 3,
        imageUrl: 'https://example.com/header.png',
        description: 'Deskripsi',
        programStudi: 'Teknik Informatika',
        scheduleDay: 'Senin',
        scheduleTime: '08:00 - 09:40 WIB',
        room: 'Lab 1',
        requiresEnrollment: false,
      ),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('ProfileStatCard handles long badge labels on narrow screens without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(340, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.menu_book_rounded,
                    iconColor: AppColors.primaryDark,
                    badgeText: 'KRS Aktif (3 Matkul)',
                    badgeBg: AppColors.primarySubtle,
                    badgeFg: AppColors.primaryDark,
                    statValue: '9',
                    statLabel: 'Total KRS',
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: AppColors.success,
                    badgeText: 'Terkumpul',
                    badgeBg: AppColors.successBg,
                    badgeFg: AppColors.successText,
                    statValue: '2',
                    statLabel: 'Tugas Selesai',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('KRS Aktif (3 Matkul)'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('Logout dialog returns both ProfileScreen and DosenProfileScreen to LoginScreen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const ProfileScreen(),
      ),
    );

    final studentLogoutBtn = find.text('Keluar dari Akun');
    await tester.ensureVisible(studentLogoutBtn);
    await tester.tap(studentLogoutBtn);
    await tester.pumpAndSettle();

    expect(find.text('Keluar'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('dosen_logout_app'),
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const Scaffold(body: DosenProfileScreen()),
      ),
    );

    final dosenLogoutBtn = find.text('Keluar dari Akun Dosen');
    await tester.ensureVisible(dosenLogoutBtn);
    await tester.tap(dosenLogoutBtn);
    await tester.pumpAndSettle();

    expect(find.text('Keluar'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('HomeScreen Ambil Kursus CTA navigates to ExploreCoursesScreen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    final ambilBtn = find.text('Ambil Kursus');
    if (ambilBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(ambilBtn.first);
      await tester.tap(ambilBtn.first);
      await tester.pumpAndSettle();
      expect(find.text('Eksplorasi Kursus'), findsOneWidget);
      expect(find.text('Katalog Mata Kuliah'), findsOneWidget);
    }
  });

  testWidgets('CreateCourseScreen shows centered popup when required fields are missing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CreateCourseScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    final saveBtn = find.text('Simpan & Buat Kursus');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Kolom Wajib Belum Diisi'), findsOneWidget);
    expect(find.textContaining('Ruangan Kelas'), findsOneWidget);
    expect(find.textContaining('Foto Header Kursus'), findsWidgets);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('CourseEnrollBottomSheet shows centered popup when required key is empty', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                showCourseEnrollBottomSheet(
                  context: context,
                  courseCode: 'TIK2610Q',
                  courseTitle: 'Sistem Cerdas',
                  lecturerName: 'Dosen Satu',
                  sksLabel: '3 SKS',
                  requiresKey: true,
                  isProdiVariant: true,
                );
              },
              child: const Text('Buka Sheet'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Sheet'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar Kursus'));
    await tester.pumpAndSettle();

    expect(find.text('Kunci Pendaftaran Diperlukan'), findsOneWidget);
    expect(
      find.text('Harap masukkan password pendaftaran kursus terlebih dahulu.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  test('SubmissionModel.fromJson fills studentNim from joined profiles when column is empty', () {
    final model = SubmissionModel.fromJson({
      'id': 'sub-1',
      'course_code': 'TIK2610W',
      'week_number': 1,
      'assignment_title': 'Tugas 1',
      'user_id': 'u-1',
      'student_name': '',
      'student_nim': '',
      'file_name': 'laporan.pdf',
      'file_url': 'https://example.com/laporan.pdf',
      'profiles': {
        'nama_lengkap': 'Rizki Ramadhani',
        'nim': '23103041087',
      },
    });

    expect(model.studentName, 'Rizki Ramadhani');
    expect(model.studentNim, '23103041087');
  });

  testWidgets('Skeleton widgets render properly during loading states', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CourseListSkeleton(itemCount: 2),
                StudentListSkeleton(itemCount: 2),
                ChatbotTypingSkeleton(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(ShimmerEffect), findsWidgets);
    expect(find.byType(SkeletonBox), findsWidgets);
    expect(find.text('Asisten AI sedang berpikir...'), findsOneWidget);
  });

  testWidgets('ProfileStatCard never overflows on small screens with long badges', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: const [
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.book,
                    badgeText: 'KRS Aktif (3 Matkul Sangat Panjang Sekali)',
                    badgeBg: AppColors.primarySubtle,
                    badgeFg: AppColors.primaryDark,
                    statValue: '24',
                    statLabel: 'Total KRS SKS',
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.check,
                    badgeText: 'Terkumpul Sangat Lengkap Sekali',
                    badgeBg: AppColors.successBg,
                    badgeFg: AppColors.successText,
                    statValue: '12',
                    statLabel: 'Tugas Selesai',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets(
      'DosenCourseDetailScreen renders syllabus cards without horizontal overflow on narrow screens',
      (tester) async {
    tester.view.physicalSize = const Size(340, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const samplePngUri =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const DosenCourseDetailScreen(
          courseName: 'Tugas Akhir Semester Ganjil',
          courseCode: 'TIK2610D',
          sks: '4 SKS',
          imageUrl: samplePngUri,
          studentCount: 120,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Ada Tugas'), findsWidgets);
    expect(find.text('Data Mahasiswa'), findsOneWidget);
  });

  testWidgets(
      'CourseDetailScreen handles empty syllabus without infinite skeleton or overflow on narrow screens',
      (tester) async {
    tester.view.physicalSize = const Size(340, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const samplePngUri =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const CourseDetailScreen(
          courseName: 'Realita Virtual',
          courseCode: 'TIK2610J',
          imageUrl: samplePngUri,
          syllabi: [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CourseDetailSkeleton), findsNothing);
    expect(find.text('Belum ada materi kuliah'), findsOneWidget);
  });

  test('ChatbotService enforces kuliah and e-learning scope and refuses off-topic prompts', () async {
    final studentPrompt = ChatbotService.instance.defaultSystemPrompt;
    final dosenPrompt = ChatbotService(personaRole: ChatbotPersonaRole.dosen).defaultSystemPrompt;

    expect(studentPrompt, contains('CAKUPAN TOPIK YANG BOLEH DIJAWAB'));
    expect(studentPrompt, contains('BATASAN KETAT'));
    expect(studentPrompt, contains('E-Learning UNWAHAS'));
    expect(studentPrompt, contains('TOLAK DENGAN SOPAN'));
    expect(dosenPrompt, contains('Dosen UNWAHAS'));
    expect(dosenPrompt, contains('RPS'));

    final thesisReply = await ChatbotService.instance.sendMessage(
      prompt: 'Bagaimana cara menyusun tinjauan pustaka skripsi dan sitasi jurnal?',
    );
    expect(thesisReply, contains('Karya Ilmiah'));
    expect(thesisReply, isNot(contains('hanya dapat menjawab pertanyaan yang berkaitan dengan')));

    final framedAcademicReply = await ChatbotService.instance.sendMessage(
      prompt: 'studi kasus resep makanan sehat untuk tugas kuliah gizi',
    );
    expect(framedAcademicReply, isNot(contains('hanya dapat menjawab pertanyaan yang berkaitan dengan')));

    final recipeRefusal = await ChatbotService.instance.sendMessage(
      prompt: 'kasih resep nasi goreng spesial buat makan malam',
    );
    expect(recipeRefusal, contains('hanya dapat menjawab pertanyaan yang berkaitan dengan'));

    final gameRefusal = await ChatbotService.instance.sendMessage(
      prompt: 'rekomendasi build item mobile legends tersakit',
    );
    expect(gameRefusal, contains('hanya dapat menjawab pertanyaan yang berkaitan dengan'));
  });
}
