class User {
  final int? id;
  final String username;
  final String password;
  final String fullName;

  const User({
    this.id,
    required this.username,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'fullName': fullName,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String,
      password: map['password'] as String,
      fullName: map['fullName'] as String,
    );
  }
}
