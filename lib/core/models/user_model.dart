class UserModel {
  final String id;
  final String identifierId; // NIM untuk mahasiswa atau NIDN/NIP untuk dosen
  final String email;
  final String role; // 'mahasiswa' atau 'dosen'
  final String namaLengkap;

  const UserModel({
    required this.id,
    required this.identifierId,
    required this.email,
    required this.role,
    required this.namaLengkap,
  });

  bool get isDosen => role.toLowerCase() == 'dosen';
  bool get isMahasiswa => role.toLowerCase() == 'mahasiswa';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      identifierId: json['identifier_id'] as String? ?? json['identifierId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'mahasiswa',
      namaLengkap: json['nama_lengkap'] as String? ?? json['namaLengkap'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'identifier_id': identifierId,
      'email': email,
      'role': role,
      'nama_lengkap': namaLengkap,
    };
  }

  UserModel copyWith({
    String? id,
    String? identifierId,
    String? email,
    String? role,
    String? namaLengkap,
  }) {
    return UserModel(
      id: id ?? this.id,
      identifierId: identifierId ?? this.identifierId,
      email: email ?? this.email,
      role: role ?? this.role,
      namaLengkap: namaLengkap ?? this.namaLengkap,
    );
  }
}
