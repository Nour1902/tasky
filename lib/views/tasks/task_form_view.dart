import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../shared/custom_input.dart';
import '../shared/theme.dart';

class TaskFormView extends StatefulWidget {
  final TaskModel? task; // Si non null, on est en mode modification

  const TaskFormView({super.key, this.task});

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  
  String _category = "Travail";
  String _priority = "Medium";
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1)); // Par défaut demain

  final _taskController = TaskController.instance;
  final _authController = AuthController.instance;

  final List<String> _categories = ["Travail", "Personnel", "Études", "Santé", "Loisirs"];
  final List<String> _priorities = ["Low", "Medium", "High"];

  bool get _isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final t = widget.task!;
      _titleController.text = t.title;
      _descController.text = t.description ?? "";
      _category = t.category;
      _priority = t.priority;
      _dueDate = t.dueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      final user = _authController.currentUser;
      if (user == null) return;

      bool success;
      if (_isEditMode) {
        final updatedTask = widget.task!.copyWith(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: _dueDate,
        );
        success = await _taskController.updateTask(updatedTask);
      } else {
        success = await _taskController.addTask(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: _dueDate,
          userId: user.id!,
        );
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isEditMode ? "Tâche modifiée avec succès !" : "Tâche ajoutée avec succès !"),
              backgroundColor: AppTheme.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_taskController.errorMessage ?? "Erreur lors de l'enregistrement"),
              backgroundColor: AppTheme.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Color _getPriorityColor(String p) {
    switch (p) {
      case 'High':
        return AppTheme.danger;
      case 'Medium':
        return AppTheme.warning;
      case 'Low':
      default:
        return AppTheme.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formattedDate = DateFormat('dd MMMM yyyy', 'fr_FR').format(_dueDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Modifier la tâche" : "Nouvelle tâche"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: _taskController,
        builder: (context, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Titre
                    CustomInput(
                      controller: _titleController,
                      labelText: "Titre de la tâche",
                      hintText: "Qu'allez-vous faire ?",
                      prefixIcon: Icons.title_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return "Le titre est obligatoire";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    // Description
                    TextFormField(
                      controller: _descController,
                      maxLines: 4,
                      style: TextStyle(
                        color: theme.brightness == Brightness.light 
                            ? const Color(0xFF111827) 
                            : const Color(0xFFF9FAFB),
                      ),
                      decoration: InputDecoration(
                        labelText: "Description (Optionnel)",
                        hintText: "Ajoutez des détails sur cette tâche...",
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(bottom: 56.0),
                          child: Icon(Icons.description_outlined, color: theme.primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Catégorie
                    Text(
                      "Catégorie",
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.category_outlined, color: theme.primaryColor),
                      ),
                      items: _categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _category = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    // Priorité
                    Text(
                      "Priorité",
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _priorities.map((p) {
                        final isSelected = _priority == p;
                        final color = _getPriorityColor(p);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Center(child: Text(p == 'High' ? 'Haute' : p == 'Medium' ? 'Moyenne' : 'Basse')),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _priority = p;
                                  });
                                }
                              },
                              showCheckmark: false,
                              selectedColor: color,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    // Date d'échéance
                    Text(
                      "Date d'échéance",
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => _selectDueDate(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.brightness == Brightness.light 
                                ? AppTheme.borderLight 
                                : AppTheme.borderDark,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calendar_today_rounded, color: theme.primaryColor),
                                const SizedBox(width: 12),
                                Text(
                                  formattedDate,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                            Icon(Icons.arrow_drop_down_rounded, color: theme.hintColor),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Enregistrer
                    _taskController.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _saveTask,
                            child: Text(_isEditMode ? "Enregistrer les modifications" : "Créer la tâche"),
                          ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
