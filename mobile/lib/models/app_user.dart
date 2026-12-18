class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.publisherId,
  });
  final int id;
  final String name;
  final String email;
  final int? publisherId;

  factory AppUser.fromJson(Map<String, dynamic> json, {int? publisherId}) =>
      AppUser(
        id: (json['id'] as num).toInt(),
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        publisherId: publisherId,
      );

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: (map['id'] as num).toInt(),
    name: map['name']?.toString() ?? '',
    email: map['email']?.toString() ?? '',
    publisherId: map['publisher_id'] == null
        ? null
        : (map['publisher_id'] as num).toInt(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'publisher_id': publisherId,
  };
}
