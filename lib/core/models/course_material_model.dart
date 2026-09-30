class CourseMaterialModel {
  final String id;
  final String courseId;
  final int weekNumber;
  final String title;
  final String date;
  final String description;
  final String? fileUrl;
  final bool hasAssignment;

  const CourseMaterialModel({
    required this.id,
    required this.courseId,
    required this.weekNumber,
    required this.title,
    required this.date,
    required this.description,
    this.fileUrl,
    this.hasAssignment = false,
  });

  String get weekLabel => 'Minggu $weekNumber • $date';

  factory CourseMaterialModel.fromJson(Map<String, dynamic> json) {
    return CourseMaterialModel(
      id: json['id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? json['courseId'] as String? ?? '',
      weekNumber: json['week_number'] as int? ?? json['weekNumber'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      description: json['description'] as String? ?? '',
      fileUrl: json['file_url'] as String? ?? json['fileUrl'] as String?,
      hasAssignment: json['has_assignment'] as bool? ?? json['hasAssignment'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'week_number': weekNumber,
      'title': title,
      'date': date,
      'description': description,
      'file_url': fileUrl,
      'has_assignment': hasAssignment,
    };
  }

  CourseMaterialModel copyWith({
    String? id,
    String? courseId,
    int? weekNumber,
    String? title,
    String? date,
    String? description,
    String? fileUrl,
    bool? hasAssignment,
  }) {
    return CourseMaterialModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      weekNumber: weekNumber ?? this.weekNumber,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      fileUrl: fileUrl ?? this.fileUrl,
      hasAssignment: hasAssignment ?? this.hasAssignment,
    );
  }

  static const List<CourseMaterialModel> dummyMaterials = [
    CourseMaterialModel(
      id: 'mat-01',
      courseId: 'TIK2610W',
      weekNumber: 1,
      title: 'Pengenalan Metode Numerik',
      date: '7 Sep 2026',
      description: 'Mempelajari konsep dasar metode numerik, galat (error), dan aproksimasi komputasi.',
      fileUrl: 'https://storage.supabase.co/materials/mat-01.pdf',
      hasAssignment: false,
    ),
    CourseMaterialModel(
      id: 'mat-02',
      courseId: 'TIK2610W',
      weekNumber: 2,
      title: 'Akar Persamaan Non-Linear',
      date: '14 Sep 2026',
      description: 'Pelajari metode Biseksi dan Regula Falsi. Kerjakan tugas evaluasi mingguan.',
      fileUrl: 'https://storage.supabase.co/materials/mat-02.pdf',
      hasAssignment: true,
    ),
    CourseMaterialModel(
      id: 'mat-03',
      courseId: 'TIK2610W',
      weekNumber: 3,
      title: 'Sistem Persamaan Linier & Eliminasi Gauss',
      date: '21 Sep 2026',
      description: 'Materi kuliah interaktif dan notebook kode Python NumPy.',
      fileUrl: 'https://storage.supabase.co/materials/mat-03.pdf',
      hasAssignment: false,
    ),
    CourseMaterialModel(
      id: 'mat-04',
      courseId: 'TIK2610W',
      weekNumber: 4,
      title: 'Interpolasi & Regresi Polinomial',
      date: '28 Sep 2026',
      description: 'Pendekatan kurva data diskrit dengan metode Lagrange dan Newton.',
      fileUrl: 'https://storage.supabase.co/materials/mat-04.pdf',
      hasAssignment: true,
    ),
  ];
}
