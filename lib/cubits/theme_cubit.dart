import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/prefs_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final PrefsService prefs;

  ThemeCubit(this.prefs, {ThemeMode initialMode = ThemeMode.light})
      : super(initialMode);

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggleTheme() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    await prefs.saveThemeMode(next);
  }
}
