class User {
  final String id;
  final String email;
  final String name;
  final String role;
  final DateTime? createdAt;
  final Map<String, dynamic>? sapData;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.createdAt,
    this.sapData,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt'])
          : null,
      sapData: json['sapData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'createdAt': createdAt?.toIso8601String(),
      'sapData': sapData,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    DateTime? createdAt,
    Map<String, dynamic>? sapData,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      sapData: sapData ?? this.sapData,
    );
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isTechnician => role.toLowerCase() == 'technician';
}
