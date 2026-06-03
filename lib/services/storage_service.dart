import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  static SharedPreferences? _prefs;

  StorageService._init();

  Future<void> initStorage() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Session utilisateur
  Future<void> saveUserSession(int userId, String username) async {
    await _prefs?.setBool('is_logged_in', true);
    await _prefs?.setInt('user_id', userId);
    await _prefs?.setString('username', username);
  }

  Future<void> clearUserSession() async {
    await _prefs?.remove('is_logged_in');
    await _prefs?.remove('user_id');
    await _prefs?.remove('username');
  }

  bool isLoggedIn() {
    return _prefs?.getBool('is_logged_in') ?? false;
  }

  int? getUserId() {
    return _prefs?.getInt('user_id');
  }

  String? getUsername() {
    return _prefs?.getString('username');
  }

  // Paramètres de Thème
  Future<void> setDarkMode(bool isDark) async {
    await _prefs?.setBool('is_dark_mode', isDark);
  }

  bool isDarkMode() {
    return _prefs?.getBool('is_dark_mode') ?? false;
  }
}
