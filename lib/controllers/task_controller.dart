import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';

class TaskController extends ChangeNotifier {
  static final TaskController instance = TaskController._init();
  TaskController._init();

  final DatabaseService _dbService = DatabaseService.instance;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Filtres actifs
  String _searchQuery = "";
  String _selectedCategory = "Toutes";
  String _selectedPriority = "Toutes";

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedPriority => _selectedPriority;

  // Filtrer les tâches dynamiquement
  List<TaskModel> get filteredTasks {
    return _tasks.where((task) {
      final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (task.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesCategory = _selectedCategory == "Toutes" || task.category == _selectedCategory;
      final matchesPriority = _selectedPriority == "Toutes" || task.priority == _selectedPriority;
      return matchesSearch && matchesCategory && matchesPriority;
    }).toList();
  }

  // --- STATISTIQUES ---
  int get totalTasksCount => _tasks.length;
  int get completedTasksCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasksCount => _tasks.where((t) => !t.isCompleted).length;
  double get completionRate => _tasks.isEmpty ? 0.0 : (completedTasksCount / totalTasksCount);

  // Charger les tâches depuis la base de données
  Future<void> loadTasks(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _dbService.getTasks(userId);
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des tâches.";
    }

    _isLoading = false;
    notifyListeners();
  }

  // Créer une tâche
  Future<bool> addTask({
    required String title,
    String? description,
    required String category,
    required String priority,
    required DateTime dueDate,
    required int userId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newTask = TaskModel(
        userId: userId,
        title: title,
        description: description,
        category: category,
        priority: priority,
        dueDate: dueDate,
      );

      final id = await _dbService.createTask(newTask);
      if (id > 0) {
        _tasks.add(newTask.copyWith(id: id));
        // Trier à nouveau par date d'échéance
        _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = "Erreur lors de l'ajout de la tâche.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Modifier une tâche (complète)
  Future<bool> updateTask(TaskModel task) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _dbService.updateTask(task);
      if (success > 0) {
        final index = _tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) {
          _tasks[index] = task;
          _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = "Erreur lors de la modification.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Basculer le statut complété d'une tâche
  Future<bool> toggleTaskStatus(TaskModel task) async {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    return await updateTask(updatedTask);
  }

  // Supprimer une tâche
  Future<bool> deleteTask(int taskId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _dbService.deleteTask(taskId);
      if (success > 0) {
        _tasks.removeWhere((t) => t.id == taskId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = "Erreur lors de la suppression.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // --- FILTRES ---
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedPriority(String priority) {
    _selectedPriority = priority;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = "";
    _selectedCategory = "Toutes";
    _selectedPriority = "Toutes";
    notifyListeners();
  }
}
