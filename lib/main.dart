import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'controllers/auth_controller.dart';
import 'controllers/theme_controller.dart';
import 'services/database_service.dart';
import 'services/storage_service.dart';
import 'views/auth/login_view.dart';
import 'views/dashboard/dashboard_view.dart';
import 'views/shared/theme.dart';

void main() async {
  // Garantir que le framework Flutter est prêt avant d'appeler du code asynchrone
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser les services de persistance locaux
  await StorageService.instance.initStorage();
  await DatabaseService.instance.initDatabase();

  // Charger le thème préféré de l'utilisateur (Sombre/Clair)
  await ThemeController.instance.loadThemePreference();

  // Charger la session de l'utilisateur actuel si elle existe
  await AuthController.instance.checkSession();

  // Initialiser le système de dates pour la langue française
  await initializeDateFormatting('fr_FR', null);

  runApp(const TaskyApp());
}

class TaskyApp extends StatelessWidget {
  const TaskyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;
    final authController = AuthController.instance;

    return ListenableBuilder(
      listenable: themeController,
      builder: (context, child) {
        return MaterialApp(
          title: 'Tasky - Gestionnaire de Tâches',
          debugShowCheckedModeBanner: false,
          
          // Configuration du Thème (Clair & Sombre)
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          
          // Choix de l'écran initial (Dashboard si connecté, sinon Login)
          home: authController.currentUser != null
              ? const DashboardView()
              : const LoginView(),
        );
      },
    );
  }
}
