enum SyllabusStatus {
  completed,
  active,
  locked,
}

class SyllabusModel {
  final int weekNumber;
  final String date;
  final String title;
  final String description;
  final SyllabusStatus status;

  const SyllabusModel({
    required this.weekNumber,
    required this.date,
    required this.title,
    required this.description,
    required this.status,
  });

  String get weekLabel => 'Minggu $weekNumber • $date';
  bool get isLocked => status == SyllabusStatus.locked;

  static const List<SyllabusModel> dummySyllabus = [
    SyllabusModel(
      weekNumber: 1,
      date: '7 Sep 2026',
      title: 'Pengenalan Metode Numerik',
      description: 'Mempelajari konsep dasar metode numerik, galat (error), dan aproksimasi komputasi.',
      status: SyllabusStatus.completed,
    ),
    SyllabusModel(
      weekNumber: 2,
      date: '14 Sep 2026',
      title: 'Akar Persamaan Non-Linear',
      description: 'Pelajari metode Biseksi dan Regula Falsi. Kerjakan tugas evaluasi mingguan.',
      status: SyllabusStatus.active,
    ),
    SyllabusModel(
      weekNumber: 3,
      date: '21 Sep 2026',
      title: 'Sistem Persamaan Linier & Eliminasi Gauss',
      description: 'Materi kuliah interaktif dan notebook kode Python NumPy.',
      status: SyllabusStatus.locked,
    ),
    SyllabusModel(
      weekNumber: 4,
      date: '28 Sep 2026',
      title: 'Interpolasi & Regresi Polinomial',
      description: 'Pendekatan kurva data diskrit dengan metode Lagrange dan Newton.',
      status: SyllabusStatus.locked,
    ),
  ];
}
