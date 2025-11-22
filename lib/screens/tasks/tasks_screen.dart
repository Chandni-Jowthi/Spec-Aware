import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      if (authProvider.user != null) {
        taskProvider.loadUserTasks(authProvider.user!.uid);
      }
    });
  }

  Color _getTimeOfDayColor(String timeOfDay) {
    switch (timeOfDay) {
      case 'Morning':
        return AppColors.info;
      case 'Afternoon':
        return AppColors.warning;
      case 'Evening':
        return AppColors.accent;
      case 'Night':
        return AppColors.primary;
      default:
        return AppColors.grey500;
    }
  }

  Icon _getTimeOfDayIcon(String timeOfDay) {
    switch (timeOfDay) {
      case 'Morning':
        return const Icon(Icons.wb_sunny);
      case 'Afternoon':
        return const Icon(Icons.wb_sunny_outlined);
      case 'Evening':
        return const Icon(Icons.wb_twilight);
      case 'Night':
        return const Icon(Icons.nightlight_round);
      default:
        return const Icon(Icons.access_time);
    }
  }

  Future<void> _saveProgress(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    try {
      final snapshot = {
        'userId': authProvider.user!.uid,
        'timestamp': FieldValue.serverTimestamp(),
        'totalTasks': taskProvider.totalTasksCount,
        'completedTasks': taskProvider.completedTasksCount,
        'completionPercentage': taskProvider.completionPercentage,
        'tasks': taskProvider.tasks
            .map(
              (task) => {
                'id': task.id,
                'title': task.title,
                'timeOfDay': task.timeOfDay,
                'isCompleted': task.isCompleted,
              },
            )
            .toList(),
      };

      await FirebaseFirestore.instance
          .collection('task_progress')
          .add(snapshot);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Progress saved!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _exportToPDF(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Generating report...'),
          ],
        ),
      ),
    );

    try {
      final dateStr = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
      final report = _generateTextReport(taskProvider);
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/task_report_$dateStr.txt');
      await file.writeAsString(report);

      final storageRef = FirebaseStorage.instance.ref().child(
        'exports/${authProvider.user!.uid}/task_report_$dateStr.txt',
      );
      await storageRef.putFile(file);

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report exported to Firebase Storage!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _generateTextReport(TaskProvider taskProvider) {
    final buffer = StringBuffer();
    buffer.writeln('DAILY ROUTINE PROGRESS REPORT');
    buffer.writeln(
      'Generated: ${DateFormat('MMMM d, y - h:mm a').format(DateTime.now())}',
    );
    buffer.writeln('=' * 50);
    buffer.writeln(
      'SUMMARY: ${taskProvider.completedTasksCount}/${taskProvider.totalTasksCount} tasks (${taskProvider.completionPercentage.toStringAsFixed(1)}%)',
    );
    buffer.writeln();

    for (final timeOfDay in ['Morning', 'Afternoon', 'Evening', 'Night']) {
      final tasks = taskProvider.getTasksByTimeOfDay(timeOfDay);
      if (tasks.isEmpty) continue;
      buffer.writeln('$timeOfDay ROUTINE:');
      for (final task in tasks) {
        buffer.writeln('  ${task.isCompleted ? "[✓]" : "[ ]"} ${task.title}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Routines'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'save') {
                _saveProgress(context);
              } else if (value == 'export') {
                _exportToPDF(context);
              } else if (value == 'seed') {
                _seedDefaultRoutine(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'seed',
                child: Row(
                  children: [
                    Icon(Icons.playlist_add, size: 20),
                    SizedBox(width: 8),
                    Text('Add Default Routine'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'save',
                child: Row(
                  children: [
                    Icon(Icons.save, size: 20),
                    SizedBox(width: 8),
                    Text('Save Progress'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, size: 20),
                    SizedBox(width: 8),
                    Text('Export Report'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTaskDialog(context),
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, _) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = taskProvider.tasks;

          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.task_alt,
                    size: 80,
                    color: AppColors.grey300,
                  ),
                  const SizedBox(height: 16),
                  Text('No tasks yet', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first task',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group tasks by time of day
          final timeOfDayGroups = {
            'Morning': taskProvider.getTasksByTimeOfDay('Morning'),
            'Afternoon': taskProvider.getTasksByTimeOfDay('Afternoon'),
            'Evening': taskProvider.getTasksByTimeOfDay('Evening'),
            'Night': taskProvider.getTasksByTimeOfDay('Night'),
          };

          return Column(
            children: [
              // Progress Card
              Container(
                margin: const EdgeInsets.all(AppConstants.spacingMd),
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today\'s Progress',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        Text(
                          '${taskProvider.completedTasksCount}/${taskProvider.totalTasksCount}',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    LinearProgressIndicator(
                      value: taskProvider.completionPercentage / 100,
                      backgroundColor: AppColors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation(AppColors.white),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${taskProvider.completionPercentage.toStringAsFixed(0)}% Complete',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Task Groups
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMd,
                  ),
                  itemCount: timeOfDayGroups.length,
                  itemBuilder: (context, index) {
                    final entry = timeOfDayGroups.entries.elementAt(index);
                    final timeOfDay = entry.key;
                    final tasks = entry.value;

                    if (tasks.isEmpty) return const SizedBox.shrink();

                    return _TimeOfDaySection(
                      timeOfDay: timeOfDay,
                      tasks: tasks,
                      color: _getTimeOfDayColor(timeOfDay),
                      icon: _getTimeOfDayIcon(timeOfDay),
                      onTaskToggle: (task) async {
                        await taskProvider.toggleTaskCompletion(
                          task.id!,
                          !task.isCompleted,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedTimeOfDay = 'Morning';
    String selectedCategory = 'Daily Living';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'e.g., Brush teeth 🪥',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedTimeOfDay,
                decoration: const InputDecoration(labelText: 'Time of Day'),
                items: ['Morning', 'Afternoon', 'Night']
                    .map(
                      (time) =>
                          DropdownMenuItem(value: time, child: Text(time)),
                    )
                    .toList(),
                onChanged: (value) => selectedTimeOfDay = value!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty) return;

              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              final taskProvider = Provider.of<TaskProvider>(
                context,
                listen: false,
              );

              final task = TaskModel(
                userId: authProvider.user!.uid,
                title: titleController.text,
                description: descriptionController.text,
                category: selectedCategory,
                timeOfDay: selectedTimeOfDay,
                createdAt: DateTime.now(),
              );

              await taskProvider.createTask(task);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Add Task'),
          ),
        ],
      ),
    );
  }

  Future<void> _seedDefaultRoutine(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    final defaultTasks = [
      // Morning Routine
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Help the child brush teeth 🪥',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Get dressed and wash face 👕',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Eat breakfast 🍳',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Take morning medicine (if any) 💊',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Practice simple greetings ("Good morning!") 👋',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Short sensory activity (like stretching or deep breaths) 🌈',
        description: '',
        category: 'Morning Routine',
        timeOfDay: 'Morning',
        createdAt: DateTime.now(),
      ),

      // Afternoon Routine
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Have lunch 🍚',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Playtime or outdoor walk 🚶‍♀️',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Short nap or quiet time 😴',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Educational activity (puzzle, drawing, or learning cards) 🎨',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Practice communication (ask/answer simple questions) 💬',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Snack time 🍎',
        description: '',
        category: 'Afternoon Routine',
        timeOfDay: 'Afternoon',
        createdAt: DateTime.now(),
      ),

      // Night Routine
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Dinner 🍲',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Relaxing activity (listening to calm music or reading) 🎵📖',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Bath and change into pajamas 🛁',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Reflect or talk about the day 🗓️',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Brush teeth 🪥',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
      TaskModel(
        userId: authProvider.user!.uid,
        title: 'Lights out / bedtime 😴',
        description: '',
        category: 'Night Routine',
        timeOfDay: 'Night',
        createdAt: DateTime.now(),
      ),
    ];

    for (final task in defaultTasks) {
      await taskProvider.createTask(task);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Default routine tasks added!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _TimeOfDaySection extends StatelessWidget {
  final String timeOfDay;
  final List<TaskModel> tasks;
  final Color color;
  final Icon icon;
  final Function(TaskModel) onTaskToggle;

  const _TimeOfDaySection({
    required this.timeOfDay,
    required this.tasks,
    required this.color,
    required this.icon,
    required this.onTaskToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingSm),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: IconTheme(
                  data: IconThemeData(color: color),
                  child: icon,
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Text(
                timeOfDay,
                style: AppTextStyles.titleLarge.copyWith(color: color),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
                child: Text(
                  '${tasks.length}',
                  style: AppTextStyles.labelSmall.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        ...tasks.map(
          (task) => _TaskItem(task: task, onToggle: () => onTaskToggle(task)),
        ),
        const SizedBox(height: AppConstants.spacingMd),
      ],
    );
  }
}

class _TaskItem extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;

  const _TaskItem({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        title: Text(
          task.title,
          style: AppTextStyles.bodyLarge.copyWith(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
        ),
        subtitle: task.description.isNotEmpty
            ? Text(
                task.description,
                style: AppTextStyles.bodySmall.copyWith(
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              )
            : null,
        trailing: task.isCompleted
            ? const Icon(Icons.check_circle, color: AppColors.success)
            : null,
        onTap: onToggle,
      ),
    );
  }
}
