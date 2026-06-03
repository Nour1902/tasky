import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class AuthController extends ChangeNotifier {
  static final AuthController instance = AuthController._init();
  AuthController._init();

  final DatabaseService _dbService = DatabaseService.instance;
  final StorageService _storageService = StorageService.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialise l'utilisateur à partir de la session locale SharedPreferences
  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();

    if (_storageService.isLoggedIn()) {
      final userId = _storageService.getUserId();
      final username = _storageService.getUsername();
      
      if (userId != null && username != null) {
        // Optionnel : recharger l'utilisateur de la DB pour être sûr
        _currentUser = UserModel(
          id: userId,
          username: username,
          email: '', // L'email n'est pas requis pour la session en cache
          password: '',
        );
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Connexion de l'utilisateur
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _dbService.getUser(username, password);
      if (user != null) {
        _currentUser = user;
        await _storageService.saveUserSession(user.id!, user.username);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Identifiants invalides.";
      }
    } catch (e) {
      _errorMessage = "Une erreur est survenue lors de la connexion.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Inscription d'un utilisateur
  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final exists = await _dbService.userExists(username, email);
      if (exists) {
        _errorMessage = "Ce nom d'utilisateur ou cet e-mail est déjà utilisé.";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        username: username,
        email: email,
        password: password,
      );

      final id = await _dbService.createUser(newUser);
      if (id > 0) {
        _currentUser = newUser.copyWith(id: id);
        await _storageService.saveUserSession(id, username);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Erreur lors de la création du compte.";
      }
    } catch (e) {
      _errorMessage = "Une erreur est survenue lors de l'inscription.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Déconnexion
  Future<void> logout() async {
    await _storageService.clearUserSession();
    _currentUser = null;
    notifyListeners();
  }
}
