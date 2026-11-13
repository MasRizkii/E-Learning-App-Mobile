class UserModel {
  final String id;
  final String identifierId; // NIM untuk mahasiswa atau NIDN/NIP untuk dosen
  final String email;
  final String role; // 'mahasiswa' atau 'dosen'
  final String namaLengkap;
  final String fakultas;
  final String programStudi;
  final int? semester;
  final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.identifierId,
    required this.email,
    required this.role,
    required this.namaLengkap,
    this.fakultas = '',
    this.programStudi = '',
    this.semester,
    this.avatarUrl,
  });

  bool get isDosen => role.toLowerCase() == 'dosen';
  bool get isMahasiswa => role.toLowerCase() == 'mahasiswa';

  String get initials {
    final parts = namaLengkap
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return isDosen ? 'DS' : 'MH';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawSemester = json['semester'];
    return UserModel(
      id: json['id'] as String? ?? '',
      identifierId: json['identifier_id'] as String? ?? json['identifierId'] as String? ?? json['nim'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'mahasiswa',
      namaLengkap: json['nama_lengkap'] as String? ?? json['namaLengkap'] as String? ?? '',
      fakultas: json['fakultas'] as String? ?? '',
      programStudi: json['program_studi'] as String? ?? json['programStudi'] as String? ?? '',
      semester: rawSemester is int ? rawSemester : int.tryParse('${rawSemester ?? ''}'),
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'identifier_id': identifierId,
      'email': email,
      'role': role,
      'nama_lengkap': namaLengkap,
      'fakultas': fakultas,
      'program_studi': programStudi,
      if (semester != null) 'semester': semester,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
  }

  UserModel copyWith({
    String? id,
    String? identifierId,
    String? email,
    String? role,
    String? namaLengkap,
    String? fakultas,
    String? programStudi,
    int? semester,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      identifierId: identifierId ?? this.identifierId,
      email: email ?? this.email,
      role: role ?? this.role,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      fakultas: fakultas ?? this.fakultas,
      programStudi: programStudi ?? this.programStudi,
      semester: semester ?? this.semester,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
