class CourseModel {
  final String id;
  final String title;
  final String code;
  final String lecturer;
  final String sks;
  final String imageUrl;

  const CourseModel({
    required this.id,
    required this.title,
    required this.code,
    required this.lecturer,
    required this.sks,
    required this.imageUrl,
  });

  static const List<CourseModel> dummyList = [
    CourseModel(
      id: 'TIK2610W',
      title: 'Metode Numerik',
      code: 'TIK2610W',
      lecturer: 'Dr. Budi Utomo',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK4001',
      title: 'Tugas Akhir 1',
      code: 'TIK4001',
      lecturer: 'Dr. Budi Utomo, M.Kom',
      sks: '4 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TSM102',
      title: 'Fisika Lanjut & Komputasi',
      code: 'TSM102',
      lecturer: 'Prof. Ir. Hendra Prasetyo',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK305',
      title: 'Kecerdasan Buatan',
      code: 'TIK305',
      lecturer: 'Siti Rahmawati, Ph.D',
      sks: '3 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780efad99a?w=600&auto=format&fit=crop&q=80',
    ),
    CourseModel(
      id: 'TIK208',
      title: 'Desain Antarmuka Pengguna',
      code: 'TIK208',
      lecturer: 'Anissa Larasati, M.Ds',
      sks: '2 SKS',
      imageUrl: 'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?w=600&auto=format&fit=crop&q=80',
    ),
  ];
}
