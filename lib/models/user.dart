class User {
  final int id;
  final String name;
  final String email;
  final String role; // buyer, publisher, admin

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'buyer',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'buyer').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };
}
