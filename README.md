# 📝 Tasky - Application Moderne de Gestion de Tâches

**Tasky** est une application mobile et web de gestion de tâches (To-Do List) moderne, fluide et performante. Développée avec **Flutter** et **Dart**, elle respecte scrupuleusement le patron d'architecture **MVC (Model-View-Controller)** et intègre une persistance locale hybride (SQLite et SharedPreferences) ainsi qu'une API REST externe de citations de motivation.

Cette application a été conçue pour répondre à un projet universitaire de développement mobile tout en fournissant une interface utilisateur (UI/UX) soignée, ergonomique et responsive.

---

## ✨ Fonctionnalités Clés

1. **Authentification Sécurisée (Locale)**
   - Formulaires d'inscription et de connexion complets.
   - Validation dynamique des champs en temps réel (format d'email, longueur de mot de passe).
   - Persistance de la session utilisateur (reste connecté après redémarrage de l'application).
2. **Dashboard Statistique Interactif**
   - Jauge circulaire animée affichant le taux de complétion des tâches.
   - Compteurs dynamiques des tâches totales, complétées et en attente.
   - **Consommation d'API REST** : Récupération asynchrone d'une citation de motivation quotidienne (ZenQuotes API) avec un indicateur de chargement et un système de secours local hors-ligne.
3. **Gestion Intégrale des Tâches (CRUD)**
   - **Création (Create)** : Ajouter une tâche avec titre, description optionnelle, catégorie, niveau de priorité et date d'échéance.
   - **Lecture (Read)** : Liste ordonnée de façon chronologique, dotée d'une barre de recherche performante et de filtres par catégories.
   - **Modification (Update)** : Modifier les détails de la tâche, ou basculer l'état (terminée/en attente) directement depuis la liste.
   - **Suppression (Delete)** : Glisser la tâche (Dismissible) vers la gauche ou cliquer sur supprimer avec une boîte de dialogue de confirmation.
4. **Personnalisation Avancée (Dark Mode)**
   - Basculement instantané entre le thème clair et le thème sombre avec sauvegarde persistante du choix de l'utilisateur.
5. **Expérience Premium**
   - Palette de couleurs harmonieuse (Indigo Royal, Rose Néon, Vert Émeraude).
   - Animations de transition, arcs animés et retours visuels interactifs.
   - Conception responsive (adaptée pour mobile, tablette et web).

---

## 🏛️ Architecture MVC Adoptée

L'application respecte une séparation stricte des responsabilités selon le patron **MVC** :

```text
lib/
├── main.dart                  # Point d'entrée de l'application
├── models/                    # 1. MODÈLES (Logique de Données)
│   ├── task_model.dart        # Structure de données et mapping SQLite d'une tâche
│   └── user_model.dart        # Structure de données et mapping SQLite d'un utilisateur
├── controllers/               # 2. CONTRÔLEURS (Logique Métier)
│   ├── auth_controller.dart   # Gère l'authentification et l'état de session utilisateur
│   ├── task_controller.dart   # Gère les opérations CRUD et le filtrage des tâches
│   └── theme_controller.dart  # Gère le changement dynamique de thème (Clair/Sombre)
├── views/                     # 3. VUES (Interface Utilisateur)
│   ├── auth/                  # Écrans de Login et Register
│   ├── dashboard/             # Tableau de bord, statistiques et citations
│   ├── tasks/                 # Formulaire d'ajout/modification de tâche et cartes interactives
│   ├── settings/              # Paramètres (mode sombre, déconnexion)
│   └── shared/                # Thème global et composants génériques (CustomInput)
└── services/                  # SERVICES UTILITIES (Persistance & API)
    ├── database_service.dart  # Initialisation SQLite, requêtes SQL d'insertion/sélection
    ├── api_service.dart       # Consommation de l'API de citations (ZenQuotes API) via HTTP
    └── storage_service.dart   # Utilisation de SharedPreferences (session et thème)
```

### Rôle de chaque composant (Utile pour votre oral/examen 💡)

* **Model (Modèle)** : Contient uniquement les classes Dart modélisant nos données (`UserModel`, `TaskModel`). Ces modèles possèdent des méthodes d'encapsulation (ex: `fromMap` et `toMap`) pour faciliter l'écriture et la lecture depuis la base de données.
* **View (Vue)** : Contient l'ensemble des widgets Flutter. Les vues sont passives : elles affichent les données exposées par les contrôleurs et lui délèguent toutes les actions utilisateurs (comme la soumission d'un formulaire).
* **Controller (Contrôleur)** : Les contrôleurs (`AuthController`, `TaskController`, `ThemeController`) héritent de `ChangeNotifier`. Ils interceptent les actions de la vue, exécutent la logique métier requise (ex: appeler les services de données) et appellent `notifyListeners()` pour rafraîchir dynamiquement les vues qui les écoutent.

---

## 💾 Persistance de Données et Schéma SQLite

L'application stocke les données dans une base de données locale **SQLite** (`tasky.db`). Elle comporte deux tables liées par une relation de type un-à-plusieurs ($1 \rightarrow N$) :

```mermaid
erDiagram
    users {
        int id PK
        string username
        string email
        string password
      }
    tasks {
        int id PK
        int user_id FK
        string title
        string description
        string category
        string priority
        string due_date
        int is_completed
      }
    users ||--o{ tasks : "possède"
```

* **Table `users`** : Enregistre les comptes utilisateurs créés localement.
* **Table `tasks`** : Enregistre les tâches. Le champ `user_id` est une clé étrangère faisant référence à l'utilisateur propriétaire, garantissant que chaque utilisateur ne voit et ne gère que ses propres tâches.

> [!NOTE]
> **Compatibilité Web (Chrome) :** SQLite n'étant pas supporté nativement dans les navigateurs web de manière simple, un système de repli (*fallback*) automatique vers des données simulées et persistées dans `SharedPreferences` a été implémenté. L'application est donc 100% fonctionnelle sur ordinateur portable (Chrome) comme sur téléphone (Android/iOS) sans configuration additionnelle !

---

## 🚀 Installation et Lancement

### Prérequis
- Installer le [SDK Flutter](https://docs.flutter.dev/get-started/install) (version stable recommandée).
- Avoir un émulateur (Android / iOS) ou utiliser le navigateur **Google Chrome** pour le Web.

### Étapes d'exécution
1. **Cloner le dépôt** :
   ```bash
   git clone <url-du-depot>
   cd tasky
   ```
2. **Récupérer les dépendances** :
   ```bash
   flutter pub get
   ```
3. **Lancer l'application** :
   * Pour démarrer sur l'appareil connecté par défaut (ou Chrome) :
     ```bash
     flutter run
     ```
   * Pour forcer l'exécution sur le navigateur Chrome :
     ```bash
     flutter run -d chrome
     ```

---

## 📚 Concepts Théoriques de Flutter pour l'Examen

Voici une synthèse des questions fréquentes de fin d'année/examens sur Flutter et ce projet :

1. **Qu'est-ce que `WidgetsFlutterBinding.ensureInitialized()` ?**
   - Cette méthode indique à Flutter de s'assurer que la liaison avec le moteur natif est totalement opérationnelle avant de lancer du code asynchrone (comme l'initialisation de SQLite ou de SharedPreferences) dans la fonction `main()`.
2. **Comment fonctionne la réactivité avec `ListenableBuilder` ou `AnimatedBuilder` ?**
   - Il s'agit de widgets d'écoute de Flutter. En leur passant un objet qui implémente `Listenable` (comme nos contrôleurs qui héritent de `ChangeNotifier`), ils reconstruisent automatiquement et uniquement la sous-partie de l'arbre de widgets concernée dès que le contrôleur appelle `notifyListeners()`.
3. **Pourquoi utiliser SQLite plutôt que SharedPreferences pour stocker les tâches ?**
   - SQLite est une base de données relationnelle structurée qui prend en charge les requêtes complexes (comme les jointures ou les tris) et gère efficacement des milliers d'enregistrements. SharedPreferences est une structure clé-valeur simple conçue pour de petites préférences (ex: un booléen `isDarkMode`), inefficace pour des données relationnelles ou dynamiques volumineuses.
4. **Pourquoi utiliser un `FutureBuilder` dans le widget de citation ?**
   - Le `FutureBuilder` est le widget idéal de Flutter pour consommer une API asynchrone à sens unique (requête HTTP GET). Il écoute l'état de complétion d'un `Future` et fournit des états clairs (`ConnectionState.waiting`, `hasError`, `hasData`) pour afficher l'interface adéquate (chargement, erreur ou données).
