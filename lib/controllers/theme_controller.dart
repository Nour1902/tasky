import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeController extends ChangeNotifier {
  static final ThemeController instance = ThemeController._init();
  ThemeController._init();

  final StorageService _storageService = StorageService.instance;
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  // Charger le thème depuis les SharedPreferences
  Future<void> loadThemePreference() async {
    await _storageService.initStorage();
    _isDarkMode = _storageService.isDarkMode();
    notifyListeners();
  }

  // Basculer le thème et le sauvegarder
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _storageService.setDarkMode(_isDarkMode);
    notifyListeners();
  }
}
