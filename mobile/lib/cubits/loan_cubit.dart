import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../data/local_db.dart';
import '../models/loan.dart';
import '../services/api_service.dart';

class LoanState {
  const LoanState({
    this.loading = false,
    this.loans = const [],
    this.error,
    this.offline = false,
  });
  final bool loading;
  final List<Loan> loans;
  final String? error;
  final bool offline;
}

class LoanCubit extends Cubit<LoanState> {
  LoanCubit(this.api, this.db) : super(const LoanState());
  final ApiService api;
  final LocalDb? db;
  Future<void> load() async {
    if (ApiConfig.offlineFirst && db != null) {
      final cached = await db!.readLoans();
      if (cached.isNotEmpty) emit(LoanState(loans: cached, offline: true));
    }
    emit(LoanState(loading: true, loans: state.loans));
    try {
      final rows = await api.getLoans();
      if (ApiConfig.offlineFirst && db != null) await db!.saveLoans(rows);
      emit(LoanState(loans: rows));
    } catch (e) {
      emit(LoanState(loans: state.loans, offline: true, error: e.toString()));
    }
  }

  Future<bool> borrow(int bookId) async {
    try {
      await api.borrow(bookId);
      await load();
      return true;
    } catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          error: e.toString(),
          offline: state.offline,
        ),
      );
      return false;
    }
  }

  Future<bool> update(int id, String status) async {
    try {
      await api.updateLoan(id, status);
      await load();
      return true;
    } catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          error: e.toString(),
          offline: state.offline,
        ),
      );
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await api.deleteLoan(id);
      await load();
      return true;
    } catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          error: e.toString(),
          offline: state.offline,
        ),
      );
      return false;
    }
  }
}
