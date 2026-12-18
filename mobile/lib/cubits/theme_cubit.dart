import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../data/local_db.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this.db) : super(ThemeMode.light);
  final LocalDb? db;
  Future<void> load() async {
    String? value;
    if (ApiConfig.offlineFirst && db != null) {
      value = await db!.getSetting('theme_mode');
    } else {
      value = (await SharedPreferences.getInstance()).getString('theme_mode');
    }
    emit(value == 'dark' ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    final value = next == ThemeMode.dark ? 'dark' : 'light';
    if (ApiConfig.offlineFirst && db != null) {
      await db!.setSetting('theme_mode', value);
    } else {
      await (await SharedPreferences.getInstance()).setString(
        'theme_mode',
        value,
      );
    }
  }
}
