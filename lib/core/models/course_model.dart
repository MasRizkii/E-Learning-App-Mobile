class CourseModel {
  final String id;
  final String courseCode; // Contoh: TIK2610W
  final String name;
  final String scheduleTime;
  final String imageUrl;
  final String dosenId;
  
  // UI helper / compatibility fields
  final String sks;
  final String lecturer;

  const CourseModel({
    required this.id,
    String? courseCode,
    String? name,
    String? code,
    String? title,
    this.scheduleTime = 'Senin, 08:00 - 10:30 WIB',
    required this.imageUrl,
    this.dosenId = 'dosen-budi-01',
    this.sks = '3 SKS',
    this.lecturer = 'Dr. Budi Utomo',
  })  : courseCode = courseCode ?? code ?? id,
        name = name ?? title ?? '';

  // Backwards compatibility getters for existing UI
  String get title => name;
  String get code => courseCode;

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? json['courseCode'] as String? ?? json['code'] as String? ?? '',
      name: json['name'] as String? ?? json['title'] as String? ?? '',
      scheduleTime: json['schedule_time'] as String? ?? json['scheduleTime'] as String? ?? 'Senin, 08:00 - 10:30 WIB',
      imageUrl: json['image_url'] as String? ?? json['imageUrl'] as String? ?? '',
      dosenId: json['dosen_id'] as String? ?? json['dosenId'] as String? ?? 'dosen-budi-01',
      sks: json['sks'] as String? ?? '3 SKS',
      lecturer: json['lecturer'] as String? ?? json['dosen_nama'] as String? ?? 'Dr. Budi Utomo',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_code': courseCode,
      'name': name,
      'schedule_time': scheduleTime,
      'image_url': imageUrl,
      'dosen_id': dosenId,
    };
  }

  CourseModel copyWith({
    String? id,
    String? courseCode,
    String? name,
    String? scheduleTime,
    String? imageUrl,
    String? dosenId,
    String? sks,
    String? lecturer,
  }) {
    return CourseModel(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      name: name ?? this.name,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      imageUrl: imageUrl ?? this.imageUrl,
      dosenId: dosenId ?? this.dosenId,
      sks: sks ?? this.sks,
      lecturer: lecturer ?? this.lecturer,
    );
  }

  static const List<CourseModel> dummyList = [
    CourseModel(
      id: 'TIK2610W',
      courseCode: 'TIK2610W',
      name: 'Metode Numerik',
      scheduleTime: 'Selasa, 10:00 - 11:40 WIB',
      imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=600&auto=format&fit=crop&q=80',
      dosenId: 'dosen-budi-01',
      sks: '3 SKS',
      lecturer: 'Dr. Budi Utomo',
    ),
    CourseModel(
      id: 'TIK4001',
      courseCode: 'TIK4001',
      name: 'Tugas Akhir 1',
      scheduleTime: 'Kamis, 13:30 - 15:30 WIB',
      imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=600&auto=format&fit=crop&q=80',
      dosenId: 'dosen-budi-01',
      sks: '4 SKS',
      lecturer: 'Dr. Budi Utomo, M.Kom',
    ),
    CourseModel(
      id: 'TSM102',
      courseCode: 'TSM102',
      name: 'Fisika Lanjut & Komputasi',
      scheduleTime: 'Senin, 08:00 - 09:40 WIB',
      imageUrl: 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=600&auto=format&fit=crop&q=80',
      dosenId: 'dosen-hendra-02',
      sks: '3 SKS',
      lecturer: 'Prof. Ir. Hendra Prasetyo',
    ),
    CourseModel(
      id: 'TIK305',
      courseCode: 'TIK305',
      name: 'Kecerdasan Buatan',
      scheduleTime: 'Rabu, 10:00 - 11:40 WIB',
      imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780efad99a?w=600&auto=format&fit=crop&q=80',
      dosenId: 'dosen-siti-03',
      sks: '3 SKS',
      lecturer: 'Siti Rahmawati, Ph.D',
    ),
    CourseModel(
      id: 'TIK208',
      courseCode: 'TIK208',
      name: 'Desain Antarmuka Pengguna',
      scheduleTime: 'Jumat, 13:30 - 15:10 WIB',
      imageUrl: 'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?w=600&auto=format&fit=crop&q=80',
      dosenId: 'dosen-anissa-04',
      sks: '2 SKS',
      lecturer: 'Anissa Larasati, M.Ds',
    ),
  ];
}
