import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../auth/login_view.dart';
import '../settings/settings_view.dart';
import '../tasks/task_form_view.dart';
import '../tasks/widgets/task_card.dart';
import 'widgets/quote_widget.dart';
import 'widgets/statistics_widget.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final _authController = AuthController.instance;
  final _taskController = TaskController.instance;
  final _searchController = TextEditingController();

  final List<String> _categories = ["Toutes", "Travail", "Personnel", "Études", "Santé", "Loisirs"];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _taskController.setSearchQuery(_searchController.text);
    });
    
    // Charger les tâches de l'utilisateur connecté
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_authController.currentUser != null) {
        _taskController.loadTasks(_authController.currentUser!.id!);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleLogout() async {
    await _authController.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = _authController.currentUser;

    if (user == null) {
      return const LoginView();
    }

    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_taskController, _authController]),
        builder: (context, child) {
          final tasksList = _taskController.filteredTasks;
          
          return SafeArea(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Profil et En-tête
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Bonjour,",
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                                    ),
                                  ),
                                  Text(
                                    user.username,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontSize: 24,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.settings_outlined),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const SettingsView()),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.logout_rounded),
                                    color: theme.colorScheme.error,
                                    onPressed: _handleLogout,
                                  ),
                                ],
                              )
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Stats
                          StatisticsWidget(
                            totalTasks: _taskController.totalTasksCount,
                            completedTasks: _taskController.completedTasksCount,
                            completionRate: _taskController.completionRate,
                          ),
                          const SizedBox(height: 12),
                          // API Quote
                          const QuoteWidget(),
                          const SizedBox(height: 20),
                          // Barre de recherche
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: "Rechercher une tâche...",
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Filtres Catégories
                          SizedBox(
                            height: 40,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final category = _categories[index];
                                final isSelected = _taskController.selectedCategory == category;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ChoiceChip(
                                    label: Text(category),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      if (selected) {
                                        _taskController.setSelectedCategory(category);
                                      }
                                    },
                                    showCheckmark: false,
                                    labelStyle: TextStyle(
                                      color: isSelected 
                                          ? Colors.white 
                                          : theme.brightness == Brightness.light 
                                              ? Colors.black87 
                                              : Colors.white70,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                    selectedColor: theme.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: _taskController.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                      ),
                    )
                  : tasksList.isEmpty
                      ? _buildEmptyState(theme)
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: tasksList.length,
                          itemBuilder: (context, index) {
                            final task = tasksList[index];
                            return TaskCard(
                              task: task,
                              onToggle: () => _taskController.toggleTaskStatus(task),
                              onDelete: () => _taskController.deleteTask(task.id!),
                              onEdit: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TaskFormView(task: task),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TaskFormView()),
          );
        },
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.assignment_turned_in_outlined,
                size: 80,
                color: theme.hintColor.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                "Aucune tâche trouvée",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _searchController.text.isNotEmpty || _taskController.selectedCategory != "Toutes"
                    ? "Essayez de modifier vos filtres ou votre recherche."
                    : "Commencez à organiser vos journées en ajoutant votre première tâche !",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
