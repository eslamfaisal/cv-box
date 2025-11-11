class UserCreationReq {
  String? name;
  String email;
  String password;
  String? image;

  UserCreationReq({
    required this.name,
    required this.email,
    required this.password,
    required this.image,
  });
}
