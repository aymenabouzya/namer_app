class UserProfile {
  UserProfile({
    required this.login,
    required this.birthday,
    required this.address,
    required this.postalCode,
    required this.city,
    required this.isSeller,
    this.isTechnician = false,
    this.email = '',
  });

  final String login;
  final String email;
  DateTime birthday;
  String address;
  String postalCode;
  String city;
  bool isSeller;
  final bool isTechnician;
  bool get isAdmin => isTechnician;
}
