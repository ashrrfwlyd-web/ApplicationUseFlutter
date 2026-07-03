class UserModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      id: documentId,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'USER',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
    };
  }
}
