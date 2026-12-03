import 'address.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.company,
    required this.companyBs,
    this.website,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String? website;
  final Address address;
  final ({String name, String catchPhrase}) company;
  // Preserve the third company field so toJson can round-trip the full payload.
  final String companyBs;

  String get phoneDigits => phone.replaceAll(RegExp(r'[^\d+]'), '');

  factory User.fromJson(Map<String, dynamic> json) {
    final companyJson = json['company'] as Map<String, dynamic>;

    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      website: json['website'] as String?,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      company: (
        name: companyJson['name'] as String,
        catchPhrase: companyJson['catchPhrase'] as String,
      ),
      companyBs: companyJson['bs'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'address': address.toJson(),
    'phone': phone,
    'website': website,
    'company': {
      'name': company.name,
      'catchPhrase': company.catchPhrase,
      'bs': companyBs,
    },
  };

  @override
  bool operator ==(Object other) => other is User && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
