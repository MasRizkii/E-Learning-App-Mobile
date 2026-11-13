class CourseEnrollmentModel {
  final String id;
  final String courseId;
  final String courseCode;
  final String studentId;
  final DateTime? enrolledAt;

  const CourseEnrollmentModel({
    required this.id,
    required this.courseId,
    this.courseCode = '',
    required this.studentId,
    this.enrolledAt,
  });

  factory CourseEnrollmentModel.fromJson(Map<String, dynamic> json) {
    final enrolledRaw = json['enrolled_at'] ?? json['enrolledAt'];
    return CourseEnrollmentModel(
      id: json['id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? json['courseId']?.toString() ?? '',
      courseCode: (json['course_code'] as String? ?? json['courseCode'] as String? ?? '').trim().toUpperCase(),
      studentId: json['student_id']?.toString() ?? json['studentId']?.toString() ?? '',
      enrolledAt: enrolledRaw != null ? DateTime.tryParse(enrolledRaw.toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      if (courseCode.isNotEmpty) 'course_code': courseCode,
      'student_id': studentId,
      if (enrolledAt != null) 'enrolled_at': enrolledAt!.toIso8601String(),
    };
  }

  CourseEnrollmentModel copyWith({
    String? id,
    String? courseId,
    String? courseCode,
    String? studentId,
    DateTime? enrolledAt,
  }) {
    return CourseEnrollmentModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      studentId: studentId ?? this.studentId,
      enrolledAt: enrolledAt ?? this.enrolledAt,
    );
  }
}

class EnrolledStudentModel {
  final String enrollmentId;
  final String studentId;
  final String courseCode;
  final String namaLengkap;
  final String nim;
  final String email;
  final String programStudi;
  final int? semester;
  final String? avatarUrl;
  final DateTime? enrolledAt;
  final int submittedCount;

  const EnrolledStudentModel({
    required this.enrollmentId,
    required this.studentId,
    required this.courseCode,
    required this.namaLengkap,
    required this.nim,
    required this.email,
    this.programStudi = 'Teknik Informatika',
    this.semester,
    this.avatarUrl,
    this.enrolledAt,
    this.submittedCount = 0,
  });

  String get initials {
    final parts = namaLengkap.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'MH';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  factory EnrolledStudentModel.fromJson(Map<String, dynamic> json) {
    final rawEnrolled = json['enrolled_at'] ?? json['enrolledAt'];
    final rawSemester = json['semester'];
    final rawSubmitted = json['submitted_count'] ?? json['submittedCount'];
    final profileMap = json['profiles'] is Map<String, dynamic>
        ? json['profiles'] as Map<String, dynamic>
        : null;

    final name = (json['nama_lengkap'] as String?) ??
        (profileMap?['nama_lengkap'] as String?) ??
        'Mahasiswa UNWAHAS';
    final nimVal = (json['nim'] as String?) ??
        (profileMap?['nim'] as String?) ??
        (profileMap?['identifier_id'] as String?) ??
        '-';
    final emailVal = (json['email'] as String?) ??
        (profileMap?['email'] as String?) ??
        '-';
    final prodiVal = (json['program_studi'] as String?) ??
        (profileMap?['program_studi'] as String?) ??
        'Teknik Informatika';

    return EnrolledStudentModel(
      enrollmentId: (json['enrollment_id'] ?? json['id'] ?? '').toString(),
      studentId: (json['student_id'] ?? json['studentId'] ?? '').toString(),
      courseCode: (json['course_code'] as String? ?? '').trim().toUpperCase(),
      namaLengkap: name.trim().isNotEmpty ? name.trim() : 'Mahasiswa UNWAHAS',
      nim: nimVal.trim().isNotEmpty ? nimVal.trim() : '-',
      email: emailVal.trim().isNotEmpty ? emailVal.trim() : '-',
      programStudi: prodiVal.trim().isNotEmpty ? prodiVal.trim() : 'Teknik Informatika',
      semester: rawSemester is int ? rawSemester : int.tryParse('${rawSemester ?? ''}'),
      avatarUrl: (json['avatar_url'] as String?) ?? (profileMap?['avatar_url'] as String?),
      enrolledAt: rawEnrolled != null ? DateTime.tryParse(rawEnrolled.toString()) : null,
      submittedCount: rawSubmitted is int ? rawSubmitted : (int.tryParse('${rawSubmitted ?? 0}') ?? 0),
    );
  }
}
