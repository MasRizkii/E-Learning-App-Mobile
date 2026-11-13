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
  final bool hasAssignment;
  final String? deadline;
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

  const SyllabusModel({
    required this.weekNumber,
    required this.date,
    required this.title,
    required this.description,
    required this.status,
    this.hasAssignment = false,
    this.deadline,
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
  });

  SyllabusModel copyWith({
    int? weekNumber,
    String? date,
    String? title,
    String? description,
    SyllabusStatus? status,
    bool? hasAssignment,
    String? deadline,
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
  }) {
    return SyllabusModel(
      weekNumber: weekNumber ?? this.weekNumber,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      hasAssignment: hasAssignment ?? this.hasAssignment,
      deadline: deadline ?? this.deadline,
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
    );
  }

  String get weekLabel => 'Minggu $weekNumber • $date';
  bool get isLocked => status == SyllabusStatus.locked;

  factory SyllabusModel.fromJson(Map<String, dynamic> json) {
    SyllabusStatus parsedStatus;
    final statusStr = json['status']?.toString().toLowerCase();
    if (statusStr == 'completed') {
      parsedStatus = SyllabusStatus.completed;
    } else if (statusStr == 'active') {
      parsedStatus = SyllabusStatus.active;
    } else {
      parsedStatus = SyllabusStatus.locked;
    }
    return SyllabusModel(
      weekNumber: json['weekNumber'] as int? ?? json['week_number'] as int? ?? 1,
      date: json['date'] as String? ?? '7 Sep 2026',
      title: json['title'] as String? ?? 'Materi Perkuliahan',
      description: json['description'] as String? ?? '',
      status: parsedStatus,
      hasAssignment: json['hasAssignment'] as bool? ??
          json['has_assignment'] as bool? ??
          json['is_assignment'] as bool? ??
          false,
      deadline: json['deadline'] as String?,
      attachmentName: json['attachment_name'] as String? ?? json['attachmentName'] as String?,
      attachmentSize: json['attachment_size'] as String? ?? json['attachmentSize'] as String?,
      attachmentUrl: json['attachment_url'] as String? ?? json['attachmentUrl'] as String?,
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'week_number': weekNumber,
      'weekNumber': weekNumber,
      'date': date,
      'title': title,
      'description': description,
      'status': status.name,
      'hasAssignment': hasAssignment,
      'is_assignment': hasAssignment,
      if (deadline != null) 'deadline': deadline,
      if (attachmentName != null) 'attachment_name': attachmentName,
      if (attachmentSize != null) 'attachment_size': attachmentSize,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      if (assignmentTitle != null) 'assignment_title': assignmentTitle,
      if (assignmentDescription != null) 'assignment_description': assignmentDescription,
      if (assignmentFileName != null) 'assignment_file_name': assignmentFileName,
      if (assignmentFileSize != null) 'assignment_file_size': assignmentFileSize,
      if (assignmentFileUrl != null) 'assignment_file_url': assignmentFileUrl,
      if (assignmentAllowedFormats != null)
        'assignment_allowed_formats': assignmentAllowedFormats,
      if (assignmentMaxSize != null) 'assignment_max_size': assignmentMaxSize,
    };
  }

  static const List<SyllabusModel> dummySyllabus = [
    SyllabusModel(
      weekNumber: 1,
      date: '7 Sep 2026',
      title: 'Pengenalan Metode Numerik',
      description: 'Mempelajari konsep dasar metode numerik, galat (error), dan aproksimasi komputasi.',
      status: SyllabusStatus.completed,
      hasAssignment: true,
    ),
    SyllabusModel(
      weekNumber: 2,
      date: '14 Sep 2026',
      title: 'Akar Persamaan Non-Linear',
      description: 'Pelajari metode Biseksi dan Regula Falsi. Kerjakan tugas evaluasi mingguan.',
      status: SyllabusStatus.active,
      hasAssignment: true,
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

  static List<SyllabusModel> getSyllabusForCourse(String courseCode) {
    switch (courseCode.trim().toUpperCase()) {
      case 'TIK3102W':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '8 Sep 2026',
            title: 'Pengantar AI & Agent Cerdas',
            description: 'Konsep dasar kecerdasan buatan, lingkungan task, dan arsitektur agent otonom.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '15 Sep 2026',
            title: 'Algoritma Pencarian Heuristik & A*',
            description: 'Penyelesaian masalah pencarian jalur terpendek menggunakan evaluasi fungsi heuristik.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '22 Sep 2026',
            title: 'Machine Learning & Klasifikasi Terbimbing',
            description: 'Algoritma K-Nearest Neighbors (KNN), Decision Tree, dan metrik akurasi Confusion Matrix.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '29 Sep 2026',
            title: 'Multi-Layer Perceptron & Backpropagation',
            description: 'Struktur artificial neural network, fungsi aktivasi ReLU/Sigmoid, dan gradient descent.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '6 Okt 2026',
            title: 'Deep Learning & Convolutional Neural Network',
            description: 'Pengolahan citra digital dan ekstraksi fitur menggunakan layer konvolusi dan pooling.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'DKV1204W':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '9 Sep 2026',
            title: 'Prinsip Heuristik Nielsen & Fondasi UI',
            description: '10 prinsip usability heuristics, anatomi komponen antarmuka, dan konsistensi visual.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '16 Sep 2026',
            title: 'User Persona & Empathy Mapping',
            description: 'Riset kualitatif kebutuhan pengguna kampus, perumusan pain points, dan user journey map.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '23 Sep 2026',
            title: 'Information Architecture & Wireframing',
            description: 'Penyusunan alur sitemap, card sorting, dan pembuatan sketsa wireframe low-fidelity.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '30 Sep 2026',
            title: 'Design System, Tipografi & Auto-Layout Figma',
            description: 'Tokenisasi warna, komponen varian interaktif, dan panduan gaya visual modern.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '7 Okt 2026',
            title: 'Usability Testing & Evaluasi SUS',
            description: 'Pengujian prototipe ke mahasiswa dan evaluasi skor System Usability Scale.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'RPL2401W':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '10 Sep 2026',
            title: 'Metodologi Agile & Scrum Framework',
            description: 'Manajemen sprint, backlog grooming, user story, dan peran Product Owner serta Scrum Master.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '17 Sep 2026',
            title: 'Clean Architecture & Pola Desain SOLID',
            description: 'Pemisahan domain, presentation, dan data layer untuk skalabilitas kode aplikasi.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '24 Sep 2026',
            title: 'Pemodelan Domain-Driven Design (DDD)',
            description: 'Entity, Value Object, Aggregate Root, dan Repository pattern dalam implementasi sistem.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '1 Okt 2026',
            title: 'CI/CD Pipeline & Automated Unit Testing',
            description: 'Pengujian otomatis unit, widget, dan integrasi continuous delivery GitHub Actions.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '8 Okt 2026',
            title: 'Containerization Docker & Cloud Microservices',
            description: 'Orkestrasi kontainer aplikasi dan integrasi gateway API berkinerja tinggi.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'TIK3201':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '11 Sep 2026',
            title: 'Fondasi Keamanan Siber & CIA Triad',
            description: 'Prinsip Confidentiality, Integrity, Availability, serta lanskap ancaman cyber modern.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '18 Sep 2026',
            title: 'Kriptografi Kunci Simetris & Asimetris',
            description: 'Mekanisme algoritma AES, RSA, pembangkitan keypair, dan sertifikat digital SSL/TLS.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '25 Sep 2026',
            title: 'Packet Sniffing & Wireshark Analysis',
            description: 'Inspeksi paket TCP/IP, deteksi anomali protokol ARP/DNS, dan enkripsi payload.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '2 Okt 2026',
            title: 'Firewall, IDS/IPS & Hardening Server',
            description: 'Konfigurasi iptables, snort intrusion prevention, dan mitigasi serangan DDoS.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '9 Okt 2026',
            title: 'Penetration Testing & Analisis Kerentanan OWASP',
            description: 'Praktek audit kerentanan Top 10 OWASP dan penyusunan laporan security posture.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'TIK1101':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '7 Sep 2026',
            title: 'Pengantar Pemrograman & Variabel',
            description: 'Logika komputasi, struktur sintaksis dasar, tipe data primitif, dan operator aritmatika.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '14 Sep 2026',
            title: 'Struktur Kontrol Percabangan (If-Else)',
            description: 'Pengambilan keputusan logika kondisional ganda, nested if, dan seleksi switch-case.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '21 Sep 2026',
            title: 'Perulangan For, While & Nested Loop',
            description: 'Iterasi data sekuensial, kontrol break/continue, dan pemecahan pola matriks bintang.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '28 Sep 2026',
            title: 'Array 1 Dimensi & 2 Dimensi',
            description: 'Penyimpanan kumpulan data terindeks, manipulasi vektor data, dan operasi matriks.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '5 Okt 2026',
            title: 'Fungsi, Parameter & Rekursi Dasar',
            description: 'Modularisasi blok program, passing by value/reference, dan fungsi rekursif faktorial.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'FSK2101':
        return const [
          SyllabusModel(
            weekNumber: 1,
            date: '8 Sep 2026',
            title: 'Vektor & Kinematika Partikel',
            description: 'Analisis perpindahan, kecepatan sudut, percepatan tangensial, dan lintasan proyektil.',
            status: SyllabusStatus.completed,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 2,
            date: '15 Sep 2026',
            title: 'Dinamika Newton & Simulasi Gaya Gesek',
            description: 'Hukum gerak Newton, diagram benda bebas, dan simulasi numerik gaya gesek kinetik.',
            status: SyllabusStatus.active,
            hasAssignment: true,
          ),
          SyllabusModel(
            weekNumber: 3,
            date: '22 Sep 2026',
            title: 'Usaha, Energi & Teorema Kekekalan',
            description: 'Energi kinetik, potensial gravitasi, daya mekanik, dan tumbukan elastis sempurna.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 4,
            date: '29 Sep 2026',
            title: 'Osilasi Harmonik Sederhana & Bandul',
            description: 'Persamaan diferensial pegas teredam, resonansi frekuensi, dan simulasi plot osilasi.',
            status: SyllabusStatus.locked,
          ),
          SyllabusModel(
            weekNumber: 5,
            date: '6 Okt 2026',
            title: 'Termodinamika & Hukum Gas Ideal',
            description: 'Proses isotermal, isobarik, adiabatik, siklus Carnot, dan efisiensi mesin kalor.',
            status: SyllabusStatus.locked,
          ),
        ];

      case 'TIK2610W':
      default:
        return dummySyllabus;
    }
  }
}
