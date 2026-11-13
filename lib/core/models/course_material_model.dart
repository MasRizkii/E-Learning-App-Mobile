import 'syllabus_model.dart';

class CourseMaterialModel {
  final String id;
  final String courseId;
  final int weekNumber;
  final String title;
  final String date;
  final String description;
  final String? fileUrl;
  final String? attachmentName;
  final String? attachmentSize;
  final String? attachmentUrl;
  final String? assignmentTitle;
  final String? assignmentDescription;
  final String? assignmentFileName;
  final String? assignmentFileSize;
  final String? assignmentFileUrl;
  final String? assignmentAllowedFormats;
  final String? assignmentMaxSize;
  final bool hasAssignment;
  final String? deadline;
  final SyllabusStatus status;

  const CourseMaterialModel({
    required this.id,
    required this.courseId,
    required this.weekNumber,
    required this.title,
    required this.date,
    required this.description,
    this.fileUrl,
    this.attachmentName,
    this.attachmentSize,
    this.attachmentUrl,
    this.assignmentTitle,
    this.assignmentDescription,
    this.assignmentFileName,
    this.assignmentFileSize,
    this.assignmentFileUrl,
    this.assignmentAllowedFormats,
    this.assignmentMaxSize,
    this.hasAssignment = false,
    this.deadline,
    this.status = SyllabusStatus.active,
  });

  String get weekLabel => 'Minggu $weekNumber • $date';

  factory CourseMaterialModel.fromJson(Map<String, dynamic> json) {
    final statusName = (json['status'] as String? ?? 'active').toLowerCase();
    final resolvedStatus = SyllabusStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => SyllabusStatus.active,
    );
    final rawTitle = (json['title'] as String? ?? '').replaceAll('(Ada Tugas)', '').trim();
    return CourseMaterialModel(
      id: json['id'] as String? ?? '',
      courseId: json['course_code'] as String? ?? json['course_id'] as String? ?? json['courseId'] as String? ?? '',
      weekNumber: json['week_number'] as int? ?? json['weekNumber'] as int? ?? 1,
      title: rawTitle,
      date: json['date'] as String? ?? '',
      description: json['description'] as String? ?? '',
      fileUrl: json['file_url'] as String? ?? json['fileUrl'] as String? ?? json['attachment_url'] as String?,
      attachmentName: json['attachment_name'] as String? ?? json['attachmentName'] as String?,
      attachmentSize: json['attachment_size'] as String? ?? json['attachmentSize'] as String?,
      attachmentUrl: json['attachment_url'] as String? ?? json['attachmentUrl'] as String? ?? json['file_url'] as String?,
      assignmentTitle: json['assignment_title'] as String? ?? json['assignmentTitle'] as String?,
      assignmentDescription:
          json['assignment_description'] as String? ?? json['assignmentDescription'] as String?,
      assignmentFileName:
          json['assignment_file_name'] as String? ?? json['assignmentFileName'] as String?,
      assignmentFileSize:
          json['assignment_file_size'] as String? ?? json['assignmentFileSize'] as String?,
      assignmentFileUrl:
          json['assignment_file_url'] as String? ?? json['assignmentFileUrl'] as String?,
      assignmentAllowedFormats: json['assignment_allowed_formats'] as String? ??
          json['assignmentAllowedFormats'] as String?,
      assignmentMaxSize:
          json['assignment_max_size'] as String? ?? json['assignmentMaxSize'] as String?,
      hasAssignment: json['is_assignment'] as bool? ?? json['has_assignment'] as bool? ?? json['hasAssignment'] as bool? ?? false,
      deadline: json['deadline'] as String?,
      status: resolvedStatus,
    );
  }

  SyllabusModel toSyllabusModel() {
    return SyllabusModel(
      weekNumber: weekNumber,
      date: date,
      title: title,
      description: description,
      status: status,
      hasAssignment: hasAssignment,
      deadline: deadline,
      attachmentName: attachmentName,
      attachmentSize: attachmentSize,
      attachmentUrl: attachmentUrl ?? fileUrl,
      assignmentTitle: assignmentTitle,
      assignmentDescription: assignmentDescription,
      assignmentFileName: assignmentFileName,
      assignmentFileSize: assignmentFileSize,
      assignmentFileUrl: assignmentFileUrl,
      assignmentAllowedFormats: assignmentAllowedFormats,
      assignmentMaxSize: assignmentMaxSize,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_code': courseId,
      'week_number': weekNumber,
      'title': title,
      'date': date,
      'description': description,
      'file_url': fileUrl ?? attachmentUrl,
      'attachment_name': attachmentName,
      'attachment_size': attachmentSize,
      'attachment_url': attachmentUrl ?? fileUrl,
      'assignment_title': assignmentTitle,
      'assignment_description': assignmentDescription,
      'assignment_file_name': assignmentFileName,
      'assignment_file_size': assignmentFileSize,
      'assignment_file_url': assignmentFileUrl,
      'assignment_allowed_formats': assignmentAllowedFormats,
      'assignment_max_size': assignmentMaxSize,
      'is_assignment': hasAssignment,
      'deadline': deadline,
      'status': status.name,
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
    String? attachmentName,
    String? attachmentSize,
    String? attachmentUrl,
    String? assignmentTitle,
    String? assignmentDescription,
    String? assignmentFileName,
    String? assignmentFileSize,
    String? assignmentFileUrl,
    String? assignmentAllowedFormats,
    String? assignmentMaxSize,
    bool? hasAssignment,
    String? deadline,
    SyllabusStatus? status,
  }) {
    return CourseMaterialModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      weekNumber: weekNumber ?? this.weekNumber,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      fileUrl: fileUrl ?? this.fileUrl,
      attachmentName: attachmentName ?? this.attachmentName,
      attachmentSize: attachmentSize ?? this.attachmentSize,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      assignmentTitle: assignmentTitle ?? this.assignmentTitle,
      assignmentDescription: assignmentDescription ?? this.assignmentDescription,
      assignmentFileName: assignmentFileName ?? this.assignmentFileName,
      assignmentFileSize: assignmentFileSize ?? this.assignmentFileSize,
      assignmentFileUrl: assignmentFileUrl ?? this.assignmentFileUrl,
      assignmentAllowedFormats: assignmentAllowedFormats ?? this.assignmentAllowedFormats,
      assignmentMaxSize: assignmentMaxSize ?? this.assignmentMaxSize,
      hasAssignment: hasAssignment ?? this.hasAssignment,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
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
