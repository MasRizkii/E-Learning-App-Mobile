class CourseEnrollmentModel {
  final String id;
  final String courseId;
  final String studentId;

  const CourseEnrollmentModel({
    required this.id,
    required this.courseId,
    required this.studentId,
  });

  factory CourseEnrollmentModel.fromJson(Map<String, dynamic> json) {
    return CourseEnrollmentModel(
      id: json['id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? json['courseId'] as String? ?? '',
      studentId: json['student_id'] as String? ?? json['studentId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'student_id': studentId,
    };
  }

  CourseEnrollmentModel copyWith({
    String? id,
    String? courseId,
    String? studentId,
  }) {
    return CourseEnrollmentModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      studentId: studentId ?? this.studentId,
    );
  }
}
