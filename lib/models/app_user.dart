class AppUser {
  final String id;
  final String login;
  final String password;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  const AppUser({
    required this.id,
    required this.login,
    required this.password,
    this.birthday = '',
    this.address = '',
    this.postalCode = '',
    this.city = '',
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      login: data['login'] as String? ?? '',
      password: data['password'] as String? ?? '',
      birthday: data['anniversaire'] as String? ?? '',
      address: data['adresse'] as String? ?? '',
      postalCode: data['codePostal'] as String? ?? '',
      city: data['ville'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'login': login,
    'password': password,
    'anniversaire': birthday,
    'adresse': address,
    'codePostal': postalCode,
    'ville': city,
  };
}
