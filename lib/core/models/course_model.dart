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
  final String? lecturerAvatarUrl;
  final bool requiresEnrollment;
  final int studentCount;
  final String room;
  final String programStudi;
  final String description;
  final int semester;
  final int capacity;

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
    this.lecturerAvatarUrl,
    this.requiresEnrollment = false,
    this.studentCount = 0,
    this.room = 'Ruang Perkuliahan',
    this.programStudi = 'Teknik Informatika',
    this.description = '',
    this.semester = 1,
    this.capacity = 40,
  })  : courseCode = courseCode ?? code ?? id,
        name = name ?? title ?? '';

  // Backwards compatibility getters for existing UI
  String get title => name;
  String get code => courseCode;

  int get sksValue {
    final match = RegExp(r'(\d+)').firstMatch(sks);
    return match != null ? (int.tryParse(match.group(1)!) ?? 0) : 0;
  }

  String get scheduleDay {
    final parts = scheduleTime.split(',');
    return parts.first.trim();
  }

  String get scheduleClock {
    final idx = scheduleTime.indexOf(',');
    if (idx < 0) return scheduleTime.trim();
    return scheduleTime.substring(idx + 1).trim();
  }

  String get lecturerInitials {
    final clean = lecturer
        .replaceAll(RegExp(r'\b(Dr\.?|Prof\.?|Ir\.?|S\.T\.?|M\.Kom\.?|M\.T\.?|M\.Sc\.?)\b', caseSensitive: false), '')
        .trim();
    final parts = clean.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'DS';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final rawSks = json['sks'];
    final sksLabel = rawSks is int
        ? '$rawSks SKS'
        : (rawSks?.toString().contains('SKS') ?? false)
            ? rawSks.toString()
            : '${int.tryParse('${rawSks ?? 3}') ?? 3} SKS';
    final day = json['jadwal_hari'] as String?;
    final jam = json['jadwal_jam'] as String?;
    final composedSchedule = (day != null && day.isNotEmpty)
        ? '$day, ${jam ?? '-'}'
        : (json['schedule_time'] as String? ?? json['scheduleTime'] as String? ?? 'Senin, 08:00 - 10:30 WIB');
    final rawProfiles = json['profiles'];
    final joinedLecturer = rawProfiles is Map ? (rawProfiles['nama_lengkap'] as String?)?.trim() : null;
    final joinedAvatar = rawProfiles is Map ? (rawProfiles['avatar_url'] as String?)?.trim() : null;
    final resolvedLecturer = (joinedLecturer != null && joinedLecturer.isNotEmpty)
        ? joinedLecturer
        : (json['lecturer_name'] as String?)?.trim().isNotEmpty == true
            ? (json['lecturer_name'] as String).trim()
            : (json['lecturer'] as String? ?? json['dosen_nama'] as String? ?? 'Dosen Pengampu');
    final resolvedAvatar = (joinedAvatar != null && joinedAvatar.isNotEmpty)
        ? joinedAvatar
        : (json['lecturer_avatar_url'] as String?)?.trim().isNotEmpty == true
            ? (json['lecturer_avatar_url'] as String).trim()
            : (json['lecturerAvatarUrl'] as String?)?.trim();
    return CourseModel(
      id: json['id']?.toString() ?? json['kode_mk'] as String? ?? '',
      courseCode: json['kode_mk'] as String? ?? json['course_code'] as String? ?? json['courseCode'] as String? ?? json['code'] as String? ?? '',
      name: json['nama_mk'] as String? ?? json['name'] as String? ?? json['title'] as String? ?? '',
      scheduleTime: composedSchedule,
      imageUrl: json['image_url'] as String? ?? json['imageUrl'] as String? ?? '',
      dosenId: json['lecturer_id'] as String? ?? json['dosen_id'] as String? ?? json['dosenId'] as String? ?? 'dosen-budi-01',
      sks: sksLabel,
      lecturer: resolvedLecturer,
      lecturerAvatarUrl: resolvedAvatar,
      requiresEnrollment: json['enrollment_required'] as bool? ?? false,
      studentCount: json['kuota_terisi'] is int ? json['kuota_terisi'] as int : int.tryParse('${json['kuota_terisi'] ?? 0}') ?? 0,
      room: (json['ruang'] as String?)?.trim().isNotEmpty == true
          ? (json['ruang'] as String).trim()
          : (json['room'] as String? ?? 'Ruang Perkuliahan'),
      programStudi: (json['program_studi'] as String?)?.trim().isNotEmpty == true
          ? (json['program_studi'] as String).trim()
          : 'Teknik Informatika',
      description: json['description'] as String? ?? '',
      semester: json['semester'] is int ? json['semester'] as int : int.tryParse('${json['semester'] ?? 1}') ?? 1,
      capacity: json['kuota_maks'] is int ? json['kuota_maks'] as int : int.tryParse('${json['kuota_maks'] ?? 40}') ?? 40,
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
      'lecturer_name': lecturer,
      'lecturer_avatar_url': lecturerAvatarUrl,
      'ruang': room,
      'program_studi': programStudi,
      'description': description,
      'semester': semester,
      'kuota_maks': capacity,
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
    String? lecturerAvatarUrl,
    bool? requiresEnrollment,
    int? studentCount,
    String? room,
    String? programStudi,
    String? description,
    int? semester,
    int? capacity,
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
      lecturerAvatarUrl: lecturerAvatarUrl ?? this.lecturerAvatarUrl,
      requiresEnrollment: requiresEnrollment ?? this.requiresEnrollment,
      studentCount: studentCount ?? this.studentCount,
      room: room ?? this.room,
      programStudi: programStudi ?? this.programStudi,
      description: description ?? this.description,
      semester: semester ?? this.semester,
      capacity: capacity ?? this.capacity,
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
