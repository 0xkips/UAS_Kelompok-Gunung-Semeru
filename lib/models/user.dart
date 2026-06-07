class User {
  final String id;
  final String username;
  final String email;
  final String name;
  final String avatar;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.name,
    required this.avatar,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? json['email'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? 'https://i.pravatar.cc/150?u=default',
      role: json['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'name': name,
        'avatar': avatar,
        'role': role,
      };
}
