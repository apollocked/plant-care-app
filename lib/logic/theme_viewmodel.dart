import 'package:flutter/material.dart';
import 'package:plant_care_app/data/services/storage_service.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._storageService);

  final StorageService _storageService;
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  /// Until the user picks a theme, the phone's own setting decides.
  bool get isDarkMode => _themeMode == ThemeMode.system
      ? WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark
      : _themeMode == ThemeMode.dark;

  Future<void> loadThemeMode() async {
    final String? mode = _storageService.getThemeMode();
    _themeMode = mode == null
        ? ThemeMode.system
        : mode == ThemeMode.dark.name
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await _storageService.saveThemeMode(_themeMode.name);
    notifyListeners();
  }
}
