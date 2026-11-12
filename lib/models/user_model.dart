class UserModel {
  final int id;
  final String name;
  final String nim;
  final String prodi;
  final String email;
  final String username;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.name,
    required this.nim,
    required this.prodi,
    required this.email,
    required this.username,
    this.isVerified = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 1,
      name: json['name'] ?? '',
      nim: json['nim'] ?? '',
      prodi: json['prodi'] ?? 'Sistem Informasi',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      isVerified: json['is_verified'] ?? json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nim': nim,
      'prodi': prodi,
      'email': email,
      'username': username,
      'is_verified': isVerified,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? nim,
    String? prodi,
    String? email,
    String? username,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nim: nim ?? this.nim,
      prodi: prodi ?? this.prodi,
      email: email ?? this.email,
      username: username ?? this.username,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
