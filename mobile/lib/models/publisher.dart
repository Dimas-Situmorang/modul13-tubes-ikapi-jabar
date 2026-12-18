class Publisher {
  const Publisher({
    required this.id,
    required this.name,
    required this.city,
    this.description = '',
    this.bookCount = 0,
  });
  final int id;
  final String name;
  final String city;
  final String description;
  final int bookCount;
  factory Publisher.fromJson(Map<String, dynamic> json) => Publisher(
    id: (json['id'] as num).toInt(),
    name: json['nama']?.toString() ?? '',
    city: json['kota']?.toString() ?? '',
    description: json['deskripsi']?.toString() ?? '',
    bookCount: (json['jumlah_buku'] as num?)?.toInt() ?? 0,
  );
  factory Publisher.fromMap(Map<String, dynamic> map) => Publisher(
    id: (map['id'] as num).toInt(),
    name: map['name']?.toString() ?? '',
    city: map['city']?.toString() ?? '',
    description: map['description']?.toString() ?? '',
    bookCount: (map['book_count'] as num?)?.toInt() ?? 0,
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'city': city,
    'description': description,
    'book_count': bookCount,
  };
}
