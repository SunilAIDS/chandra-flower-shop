class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String location;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.location,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] as String?,
      role: json['role'] ?? 'customer',
      location: json['location'] ?? 'salem',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'location': location,
      };
}
