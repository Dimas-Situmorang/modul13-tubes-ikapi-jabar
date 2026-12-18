class Loan {
  const Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.borrowedAt,
    required this.status,
    this.returnedAt,
    this.bookTitle = '',
  });
  final int id;
  final int bookId;
  final int userId;
  final String borrowedAt;
  final String? returnedAt;
  final String status;
  final String bookTitle;

  factory Loan.fromJson(Map<String, dynamic> json) {
    final book = json['book'] is Map
        ? Map<String, dynamic>.from(json['book'] as Map)
        : <String, dynamic>{};
    return Loan(
      id: (json['id'] as num).toInt(),
      bookId: (json['book_id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      borrowedAt: json['tanggal_pinjam']?.toString() ?? '',
      returnedAt: json['tanggal_kembali']?.toString(),
      status: json['status']?.toString() ?? '',
      bookTitle: (book['judul'] ?? '').toString(),
    );
  }
  factory Loan.fromMap(Map<String, dynamic> map) => Loan(
    id: (map['id'] as num).toInt(),
    bookId: (map['book_id'] as num).toInt(),
    userId: (map['user_id'] as num).toInt(),
    borrowedAt: map['tanggal_pinjam']?.toString() ?? '',
    returnedAt: map['tanggal_kembali']?.toString(),
    status: map['status']?.toString() ?? '',
    bookTitle: map['book_title']?.toString() ?? '',
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'book_id': bookId,
    'user_id': userId,
    'tanggal_pinjam': borrowedAt,
    'tanggal_kembali': returnedAt,
    'status': status,
    'book_title': bookTitle,
  };
}
