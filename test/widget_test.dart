// Test de widget pour l'application Tasky.
//
// Nous testons l'interface utilisateur en isolation pour éviter les dépendances
// système complexes (comme SQLite ou SharedPreferences) qui nécessitent des mocks.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/views/auth/login_view.dart';

void main() {
  testWidgets('Test de fumée de l\'écran de connexion', (WidgetTester tester) async {
    // Charger la vue de connexion dans un MaterialApp de test
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginView(),
      ),
    );

    // Vérifier que les éléments clés de l'interface sont présents
    expect(find.text("Bon retour !"), findsOneWidget);
    expect(find.text("Se connecter"), findsOneWidget);
    expect(find.byIcon(Icons.playlist_add_check_rounded), findsOneWidget);
  });
}
