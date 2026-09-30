class SubmissionModel {
  final String id;
  final String materialId;
  final String studentId;
  final String? textContent;
  final String fileUrl;
  final DateTime createdAt;
  final double? grade;
  final String? feedback;

  const SubmissionModel({
    required this.id,
    required this.materialId,
    required this.studentId,
    this.textContent,
    required this.fileUrl,
    required this.createdAt,
    this.grade,
    this.feedback,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['id'] as String? ?? '',
      materialId: json['material_id'] as String? ?? json['materialId'] as String? ?? '',
      studentId: json['student_id'] as String? ?? json['studentId'] as String? ?? '',
      textContent: json['text_content'] as String? ?? json['textContent'] as String?,
      fileUrl: json['file_url'] as String? ?? json['fileUrl'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      grade: json['grade'] != null ? (json['grade'] as num).toDouble() : null,
      feedback: json['feedback'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'material_id': materialId,
      'student_id': studentId,
      'text_content': textContent,
      'file_url': fileUrl,
      'created_at': createdAt.toIso8601String(),
      if (grade != null) 'grade': grade,
      if (feedback != null) 'feedback': feedback,
    };
  }

  SubmissionModel copyWith({
    String? id,
    String? materialId,
    String? studentId,
    String? textContent,
    String? fileUrl,
    DateTime? createdAt,
    double? grade,
    String? feedback,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      materialId: materialId ?? this.materialId,
      studentId: studentId ?? this.studentId,
      textContent: textContent ?? this.textContent,
      fileUrl: fileUrl ?? this.fileUrl,
      createdAt: createdAt ?? this.createdAt,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
    );
  }
}
