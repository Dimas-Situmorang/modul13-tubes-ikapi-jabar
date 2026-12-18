class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.publisher,
    required this.stock,
    this.year,
    this.price,
    this.description,
    this.publisherId,
    this.coverUrl,
  });
  final int id;
  final String title;
  final String author;
  final String publisher;
  final int stock;
  final int? year;
  final int? price;
  final String? description;
  final int? publisherId;
  final String? coverUrl;

  factory Book.fromJson(Map<String, dynamic> json) {
    final related = json['publisher'] is Map
        ? Map<String, dynamic>.from(json['publisher'] as Map)
        : <String, dynamic>{};
    return Book(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? json['judul'] ?? '').toString(),
      author: (json['author_name'] ?? json['penulis'] ?? '').toString(),
      publisher: (json['penerbit'] ?? related['nama'] ?? '').toString(),
      stock: ((json['stock'] ?? json['stok'] ?? 0) as num).toInt(),
      year: json['tahun_terbit'] == null
          ? null
          : (json['tahun_terbit'] as num).toInt(),
      price: json['price'] == null ? null : (json['price'] as num).toInt(),
      description: json['description']?.toString(),
      publisherId: json['publisher_id'] == null
          ? null
          : (json['publisher_id'] as num).toInt(),
      coverUrl: json['cover_url']?.toString(),
    );
  }

  factory Book.fromMap(Map<String, dynamic> map) => Book(
    id: (map['id'] as num).toInt(),
    title: map['title']?.toString() ?? '',
    author: map['author']?.toString() ?? '',
    publisher: map['publisher']?.toString() ?? '',
    stock: (map['stock'] as num?)?.toInt() ?? 0,
    year: (map['year'] as num?)?.toInt(),
    price: (map['price'] as num?)?.toInt(),
    description: map['description']?.toString(),
    publisherId: (map['publisher_id'] as num?)?.toInt(),
    coverUrl: map['cover_url']?.toString(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'author': author,
    'publisher': publisher,
    'stock': stock,
    'year': year,
    'price': price,
    'description': description,
    'publisher_id': publisherId,
    'cover_url': coverUrl,
  };
}
