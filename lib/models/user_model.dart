class UserModel {
  final String name;
  final String? email;
  final String phone;
  final String password;
  final String? uid;
  String? nickname;
  String? gender;
  String? dob;

  UserModel({
    required this.name,
    this.email,
    required this.phone,
    required this.password,
    this.uid,
    this.nickname,
    this.gender,
    this.dob,
  });
}
