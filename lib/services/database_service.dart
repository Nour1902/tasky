import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  // Pour le mode Web: simulation de base de données en mémoire / SharedPreferences
  List<Map<String, dynamic>> _webUsers = [];
  List<Map<String, dynamic>> _webTasks = [];

  Future<void> initDatabase() async {
    if (kIsWeb) {
      await _initWebDatabase();
      return;
    }

    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'tasky.db');

      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
      );
    } catch (e) {
      // En cas de problème d'initialisation native, fallback sur le mode Web/Mémoire
      await _initWebDatabase();
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Table des utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Table des tâches
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        due_date TEXT NOT NULL,
        is_completed INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- INITIALISATION WEB (SIMULATION) ---
  Future<void> _initWebDatabase() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Charger les utilisateurs
    final usersJson = prefs.getString('web_users');
    if (usersJson != null) {
      _webUsers = List<Map<String, dynamic>>.from(json.decode(usersJson));
    }
    
    // Charger les tâches
    final tasksJson = prefs.getString('web_tasks');
    if (tasksJson != null) {
      _webTasks = List<Map<String, dynamic>>.from(json.decode(tasksJson));
    }
  }

  Future<void> _saveWebData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('web_users', json.encode(_webUsers));
    await prefs.setString('web_tasks', json.encode(_webTasks));
  }

  // --- LOGIQUE UTILISATEURS (AUTH) ---

  Future<int> createUser(UserModel user) async {
    if (kIsWeb || _database == null) {
      // Générer un ID auto-incrémenté pour le web
      final newId = _webUsers.isEmpty ? 1 : (_webUsers.map((u) => u['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final userMap = user.toMap();
      userMap['id'] = newId;
      _webUsers.add(userMap);
      await _saveWebData();
      return newId;
    }

    final db = _database!;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUser(String username, String password) async {
    if (kIsWeb || _database == null) {
      try {
        final match = _webUsers.firstWhere(
          (u) => u['username'] == username && u['password'] == password,
        );
        return UserModel.fromMap(match);
      } catch (_) {
        return null;
      }
    }

    final db = _database!;
    final maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<bool> userExists(String username, String email) async {
    if (kIsWeb || _database == null) {
      return _webUsers.any((u) => u['username'] == username || u['email'] == email);
    }

    final db = _database!;
    final maps = await db.query(
      'users',
      where: 'username = ? OR email = ?',
      whereArgs: [username, email],
    );
    return maps.isNotEmpty;
  }

  // --- LOGIQUE TÂCHES (CRUD) ---

  Future<int> createTask(TaskModel task) async {
    if (kIsWeb || _database == null) {
      final newId = _webTasks.isEmpty ? 1 : (_webTasks.map((t) => t['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final taskMap = task.toMap();
      taskMap['id'] = newId;
      _webTasks.add(taskMap);
      await _saveWebData();
      return newId;
    }

    final db = _database!;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<TaskModel>> getTasks(int userId) async {
    if (kIsWeb || _database == null) {
      final userTasks = _webTasks.where((t) => t['user_id'] == userId).toList();
      return userTasks.map((t) => TaskModel.fromMap(t)).toList();
    }

    final db = _database!;
    final maps = await db.query(
      'tasks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'due_date ASC',
    );

    return maps.map((t) => TaskModel.fromMap(t)).toList();
  }

  Future<int> updateTask(TaskModel task) async {
    if (kIsWeb || _database == null) {
      final index = _webTasks.indexWhere((t) => t['id'] == task.id);
      if (index != -1) {
        _webTasks[index] = task.toMap();
        await _saveWebData();
        return 1;
      }
      return 0;
    }

    final db = _database!;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int taskId) async {
    if (kIsWeb || _database == null) {
      final initialLength = _webTasks.length;
      _webTasks.removeWhere((t) => t['id'] == taskId);
      await _saveWebData();
      return _webTasks.length < initialLength ? 1 : 0;
    }

    final db = _database!;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }
}
