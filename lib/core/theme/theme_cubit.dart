import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit that manages the application theme mode.
class ThemeCubit extends Cubit<ThemeMode> {
  /// Creates a new instance of [ThemeCubit].
  ThemeCubit() : super(ThemeMode.system);

  /// Updates the application theme mode.
  void updateTheme(ThemeMode mode) => emit(mode);

  /// Toggles between light and dark theme mode.
  void toggleTheme() {
    if (state == ThemeMode.light) {
      emit(ThemeMode.dark);
    } else {
      emit(ThemeMode.light);
    }
  }
}
