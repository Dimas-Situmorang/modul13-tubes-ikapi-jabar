import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit() : super(true);
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Future<void> start() async {
    final results = await Connectivity().checkConnectivity();
    emit(results.any((r) => r != ConnectivityResult.none));
    _subscription = Connectivity().onConnectivityChanged.listen(
      (results) => emit(results.any((r) => r != ConnectivityResult.none)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
