import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../auth/login_view.dart';
import '../shared/theme.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = AuthController.instance;
    final themeController = ThemeController.instance;
    final user = authController.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([authController, themeController]),
        builder: (context, child) {
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // En-tête profil
                if (user != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: theme.primaryColor.withOpacity(0.1),
                            child: Text(
                              user.username.isNotEmpty ? user.username.substring(0, 1).toUpperCase() : "U",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.username,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email.isNotEmpty ? user.email : "Session locale active",
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                Text(
                  "Personnalisation",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: themeController.isDarkMode,
                        onChanged: (val) {
                          themeController.toggleTheme();
                        },
                        title: const Text("Mode Sombre"),
                        subtitle: const Text("Changer l'apparence de l'application"),
                        secondary: Icon(
                          themeController.isDarkMode 
                              ? Icons.dark_mode_rounded 
                              : Icons.light_mode_rounded,
                          color: theme.primaryColor,
                        ),
                        activeColor: theme.primaryColor,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                Text(
                  "À propos du projet",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.info_outline_rounded, color: theme.primaryColor),
                        title: const Text("Application Tasky"),
                        subtitle: const Text("Version 1.0.0"),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: Icon(Icons.code_rounded, color: theme.primaryColor),
                        title: const Text("Architecture"),
                        subtitle: const Text("Respect du patron de conception MVC"),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: Icon(Icons.storage_rounded, color: theme.primaryColor),
                        title: const Text("Persistance"),
                        subtitle: const Text("SQLite (sqflite) et SharedPreferences"),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                // Déconnexion
                ElevatedButton(
                  onPressed: () async {
                    await authController.logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginView()),
                        (route) => false,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.danger.withOpacity(0.1),
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(color: AppTheme.danger, width: 1.5),
                  ),
                  child: const Text("Se déconnecter"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
