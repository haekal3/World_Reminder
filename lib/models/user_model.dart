class UserModel {
  int? id;
  String username;
  String name;
  String password;

  UserModel({
    this.id,
    required this.username,
    required this.name,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'password': password,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      name: map['name'],
      password: map['password'],
    );
  }
}
