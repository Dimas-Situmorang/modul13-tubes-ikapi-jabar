import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../data/local_db.dart';
import '../models/publisher.dart';
import '../services/api_service.dart';

class PublisherState {
  const PublisherState({
    this.loading = false,
    this.items = const [],
    this.error,
    this.offline = false,
  });
  final bool loading;
  final List<Publisher> items;
  final String? error;
  final bool offline;
}

class PublisherCubit extends Cubit<PublisherState> {
  PublisherCubit(this.api, this.db) : super(const PublisherState());
  final ApiService api;
  final LocalDb? db;
  Future<void> load() async {
    if (ApiConfig.offlineFirst && db != null) {
      final cached = await db!.readPublishers();
      if (cached.isNotEmpty) emit(PublisherState(items: cached, offline: true));
    }
    emit(PublisherState(loading: true, items: state.items));
    try {
      final rows = await api.getPublishers();
      if (ApiConfig.offlineFirst && db != null) await db!.savePublishers(rows);
      emit(PublisherState(items: rows));
    } catch (e) {
      emit(
        PublisherState(items: state.items, offline: true, error: e.toString()),
      );
    }
  }

  Future<bool> save(Map<String, String> fields, {int? id}) async {
    try {
      await api.savePublisher(fields, id: id);
      await load();
      return true;
    } catch (e) {
      emit(PublisherState(items: state.items, error: e.toString()));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await api.deletePublisher(id);
      await load();
      return true;
    } catch (e) {
      emit(PublisherState(items: state.items, error: e.toString()));
      return false;
    }
  }
}
