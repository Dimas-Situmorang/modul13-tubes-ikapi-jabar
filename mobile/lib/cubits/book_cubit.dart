import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../data/local_db.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class BookState {
  const BookState({
    this.loading = false,
    this.books = const [],
    this.error,
    this.offline = false,
  });
  final bool loading;
  final List<Book> books;
  final String? error;
  final bool offline;
  BookState copyWith({
    bool? loading,
    List<Book>? books,
    String? error,
    bool? offline,
    bool clearError = false,
  }) => BookState(
    loading: loading ?? this.loading,
    books: books ?? this.books,
    error: clearError ? null : (error ?? this.error),
    offline: offline ?? this.offline,
  );
}

class BookCubit extends Cubit<BookState> {
  BookCubit(this.api, this.db) : super(const BookState());
  final ApiService api;
  final LocalDb? db;
  Future<void> load() async {
    if (ApiConfig.offlineFirst && db != null) {
      final cached = await db!.readBooks();
      if (cached.isNotEmpty) emit(BookState(books: cached, offline: true));
    }
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final books = await api.getBooks();
      if (ApiConfig.offlineFirst && db != null) await db!.saveBooks(books);
      emit(BookState(books: books));
    } catch (e) {
      emit(state.copyWith(loading: false, offline: true, error: e.toString()));
    }
  }

  Future<bool> save(
    Map<String, String> fields, {
    String? filePath,
    int? id,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await api.saveBook(fields, filePath: filePath, id: id);
      await load();
      return true;
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString(), offline: true));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await api.deleteBook(id);
      await load();
      return true;
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
      return false;
    }
  }
}
