class SubmissionModel {
  final String id;
  final String materialId;
  final String studentId;
  final String? userId;
  final String studentName;
  final String studentNim;
  final String? studentAvatar;
  final String? textContent;
  final String fileUrl;
  final String fileName;
  final String fileSize;
  final String courseCode;
  final String courseTitle;
  final String weekLabel;
  final DateTime createdAt;
  final double? grade;
  final String? feedback;
  final DateTime? gradedAt;

  const SubmissionModel({
    required this.id,
    required this.materialId,
    required this.studentId,
    this.userId,
    this.studentName = 'Mahasiswa UNWAHAS',
    this.studentNim = '220101000',
    this.studentAvatar,
    this.textContent,
    required this.fileUrl,
    this.fileName = 'Tugas_Mahasiswa.pdf',
    this.fileSize = '2.4 MB',
    this.courseCode = 'TIK2610W',
    this.courseTitle = 'Metode Numerik',
    this.weekLabel = 'Minggu 2 • Akar Persamaan Non-Linear',
    required this.createdAt,
    this.grade,
    this.feedback,
    this.gradedAt,
  });

  bool get isGraded => grade != null;
  String get gradeDisplay => isGraded ? '${grade!.toStringAsFixed(0)}/100' : 'Belum Dinilai';

  bool isOwnedBy(String? uid) {
    if (uid == null || uid.isEmpty) return false;
    return userId == uid || studentId == uid;
  }

  static String _pickNonEmpty(Iterable<dynamic> candidates, String fallback) {
    for (final c in candidates) {
      final s = c?.toString().trim() ?? '';
      if (s.isNotEmpty) return s;
    }
    return fallback;
  }

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] is Map
        ? Map<String, dynamic>.from(json['profiles'] as Map)
        : null;
    final resolvedAvatar = _pickNonEmpty(
      [profile?['avatar_url'], json['student_avatar'], json['studentAvatar']],
      '',
    );

    return SubmissionModel(
      id: json['id'] as String? ?? '',
      materialId: json['material_id'] as String? ?? json['materialId'] as String? ?? '',
      studentId: json['student_id'] as String? ?? json['studentId'] as String? ?? '',
      userId: json['user_id'] as String? ?? json['userId'] as String?,
      studentName: _pickNonEmpty(
        [profile?['nama_lengkap'], json['student_name'], json['studentName']],
        'Mahasiswa UNWAHAS',
      ),
      studentNim: _pickNonEmpty(
        [profile?['nim'], json['student_nim'], json['studentNim']],
        '',
      ),
      studentAvatar: resolvedAvatar.isNotEmpty ? resolvedAvatar : null,
      textContent: json['text_content'] as String? ?? json['textContent'] as String?,
      fileUrl: json['file_url'] as String? ?? json['fileUrl'] as String? ?? '',
      fileName: json['file_name'] as String? ?? json['fileName'] as String? ?? 'Tugas_Mahasiswa.pdf',
      fileSize: json['file_size'] as String? ?? json['fileSize'] as String? ?? '2.4 MB',
      courseCode: json['course_code'] as String? ?? json['courseCode'] as String? ?? 'TIK2610W',
      courseTitle: json['course_title'] as String? ?? json['courseTitle'] as String? ?? 'Metode Numerik',
      weekLabel: json['week_label'] as String? ?? json['weekLabel'] as String? ?? 'Minggu 2 • Tugas Evaluasi',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      grade: json['grade'] != null ? (json['grade'] as num).toDouble() : null,
      feedback: json['feedback'] as String?,
      gradedAt: json['graded_at'] != null
          ? DateTime.tryParse(json['graded_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'material_id': materialId,
      'student_id': studentId,
      if (userId != null) 'user_id': userId,
      'student_name': studentName,
      'student_nim': studentNim,
      if (studentAvatar != null) 'student_avatar': studentAvatar,
      'text_content': textContent,
      'file_url': fileUrl,
      'file_name': fileName,
      'file_size': fileSize,
      'course_code': courseCode,
      'course_title': courseTitle,
      'week_label': weekLabel,
      'created_at': createdAt.toIso8601String(),
      if (grade != null) 'grade': grade,
      if (feedback != null) 'feedback': feedback,
      if (gradedAt != null) 'graded_at': gradedAt!.toIso8601String(),
    };
  }

  SubmissionModel copyWith({
    String? id,
    String? materialId,
    String? studentId,
    String? userId,
    String? studentName,
    String? studentNim,
    String? studentAvatar,
    String? textContent,
    String? fileUrl,
    String? fileName,
    String? fileSize,
    String? courseCode,
    String? courseTitle,
    String? weekLabel,
    DateTime? createdAt,
    double? grade,
    String? feedback,
    DateTime? gradedAt,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      materialId: materialId ?? this.materialId,
      studentId: studentId ?? this.studentId,
      userId: userId ?? this.userId,
      studentName: studentName ?? this.studentName,
      studentNim: studentNim ?? this.studentNim,
      studentAvatar: studentAvatar ?? this.studentAvatar,
      textContent: textContent ?? this.textContent,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      courseCode: courseCode ?? this.courseCode,
      courseTitle: courseTitle ?? this.courseTitle,
      weekLabel: weekLabel ?? this.weekLabel,
      createdAt: createdAt ?? this.createdAt,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
      gradedAt: gradedAt ?? this.gradedAt,
    );
  }

  // Realistic seed data for demo and initial state
  static final List<SubmissionModel> dummySubmissions = [
    SubmissionModel(
      id: 'sub_001',
      materialId: 'mat_002',
      studentId: 'std_001',
      studentName: 'Arya Pratama',
      studentNim: '220101019',
      textContent: 'Saya telah menyelesaikan implementasi perbandingan metode Biseksi dan Regula Falsi menggunakan Python dan melampirkan tabel konvergensi galat.',
      fileUrl: 'https://storage.googleapis.com/elearning-unwahas/submissions/Laporan_Metode_Biseksi_Arya.pdf',
      fileName: 'Laporan_Metode_Biseksi_Arya.pdf',
      fileSize: '2.8 MB',
      courseCode: 'TIK2610W',
      courseTitle: 'Metode Numerik',
      weekLabel: 'Minggu 2 • Akar Persamaan Non-Linear',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      grade: null,
      feedback: null,
    ),
    SubmissionModel(
      id: 'sub_002',
      materialId: 'mat_002',
      studentId: 'std_002',
      studentName: 'Siti Nur Aisyah',
      studentNim: '220101045',
      textContent: 'Tugas komputasi galat toleransi 0.0001 beserta grafik kurva fungsi f(x). Mohon koreksinya Pak Budi.',
      fileUrl: 'https://storage.googleapis.com/elearning-unwahas/submissions/Tugas2_Numerik_SitiAisyah.pdf',
      fileName: 'Tugas2_Numerik_SitiAisyah.pdf',
      fileSize: '1.9 MB',
      courseCode: 'TIK2610W',
      courseTitle: 'Metode Numerik',
      weekLabel: 'Minggu 2 • Akar Persamaan Non-Linear',
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      grade: null,
      feedback: null,
    ),
    SubmissionModel(
      id: 'sub_003',
      materialId: 'mat_002',
      studentId: 'std_003',
      studentName: 'Rizki Maulana',
      studentNim: '220101012',
      textContent: 'Tugas lengkap dengan perbandingan iterasi metode Newton-Raphson dan Secant.',
      fileUrl: 'https://storage.googleapis.com/elearning-unwahas/submissions/Tugas_Metode_Numerik_Rizki.pdf',
      fileName: 'Tugas_Metode_Numerik_Rizki.pdf',
      fileSize: '3.1 MB',
      courseCode: 'TIK2610W',
      courseTitle: 'Metode Numerik',
      weekLabel: 'Minggu 2 • Akar Persamaan Non-Linear',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      grade: 92.0,
      feedback: 'Analisis galat sangat komprehensif, grafik plot tepat, dan penjelasan langkah iterasi sistematis. Pertahankan!',
      gradedAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
  ];
}
