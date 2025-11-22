import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';

class DailyRoutineScreen extends StatefulWidget {
  const DailyRoutineScreen({super.key});

  @override
  State<DailyRoutineScreen> createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeRoutine();
  }

  Future<void> _initializeRoutine() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    if (authProvider.user == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Load existing tasks from Firestore
    taskProvider.loadUserTasks(authProvider.user!.uid);
    await Future.delayed(
      const Duration(seconds: 2),
    ); // Wait for stream to populate

    // Check if we need to reset daily tasks (24-hour cycle)
    await _checkAndResetDailyTasks();

    // If no tasks exist, seed default routine automatically
    if (taskProvider.tasks.isEmpty) {
      await _seedDefaultRoutine(showMessage: false);
      await Future.delayed(const Duration(milliseconds: 500)); // Let tasks save
    }

    setState(() => _isLoading = false);
  }

  Future<void> _checkAndResetDailyTasks() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    final prefs = await SharedPreferences.getInstance();
    final lastResetKey = 'last_routine_reset_${authProvider.user!.uid}';
    final lastResetString = prefs.getString(lastResetKey);

    final now = DateTime.now();
    DateTime? lastReset;

    if (lastResetString != null) {
      lastReset = DateTime.parse(lastResetString);
    }

    // Check if 24 hours have passed since last reset
    final shouldReset =
        lastReset == null || now.difference(lastReset).inHours >= 24;

    if (shouldReset && taskProvider.tasks.isNotEmpty) {
      // Reset all completed tasks to incomplete
      for (final task in taskProvider.tasks) {
        if (task.isCompleted) {
          await taskProvider.toggleTaskCompletion(task.id!, false);
        }
      }

      // Save new reset time
      await prefs.setString(lastResetKey, now.toIso8601String());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🔄 Daily routine refreshed for a new day!'),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _seedDefaultRoutine({bool showMessage = true}) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    print('🔄 Starting to seed ${18} default routine tasks...');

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

    print('📝 Creating ${defaultTasks.length} tasks for user: ${authProvider.user!.uid}');

    int successCount = 0;
    for (final task in defaultTasks) {
      final success = await taskProvider.createTask(task);
      if (success) {
        successCount++;
      }
    }

    print('✅ Successfully created $successCount out of ${defaultTasks.length} tasks');

    if (mounted && showMessage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Default routine tasks added successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Widget _buildRoutineSection(
    String title,
    IconData icon,
    Color color,
    List<TaskModel> tasks,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.radiusLg),
                topRight: Radius.circular(AppConstants.radiusLg),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: AppConstants.spacingSm),
                Text(
                  title,
                  style: AppTextStyles.titleLarge.copyWith(color: color),
                ),
                const Spacer(),
                Text(
                  '${tasks.where((t) => t.isCompleted).length}/${tasks.length}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              child: Column(
                children: [
                  Text(
                    'No tasks yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await _seedDefaultRoutine(showMessage: true);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Default Tasks'),
                  ),
                ],
              ),
            )
          else
            ...tasks.map((task) => _buildTaskTile(task)),
        ],
      ),
    );
  }

  Widget _buildTaskTile(TaskModel task) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        return ListTile(
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (_) async {
              await taskProvider.toggleTaskCompletion(
                task.id!,
                !task.isCompleted,
              );
            },
          ),
          title: Text(
            task.title,
            style: AppTextStyles.bodyMedium.copyWith(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? AppColors.textSecondary : null,
            ),
          ),
          trailing: task.isCompleted
              ? const Icon(Icons.check_circle, color: AppColors.success)
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Routine')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Routine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset All Tasks',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Reset All Tasks?'),
                  content: const Text(
                    'This will mark all tasks as incomplete. Continue?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                final taskProvider = Provider.of<TaskProvider>(
                  context,
                  listen: false,
                );
                for (final task in taskProvider.tasks) {
                  if (task.isCompleted) {
                    await taskProvider.toggleTaskCompletion(task.id!, false);
                  }
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ All tasks reset!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, _) {
          final morningTasks = taskProvider.tasks
              .where((t) => t.timeOfDay == 'Morning')
              .toList();
          final afternoonTasks = taskProvider.tasks
              .where((t) => t.timeOfDay == 'Afternoon')
              .toList();
          final nightTasks = taskProvider.tasks
              .where((t) => t.timeOfDay == 'Night')
              .toList();

          final totalTasks = taskProvider.tasks.length;
          final completedTasks = taskProvider.tasks
              .where((t) => t.isCompleted)
              .length;
          final percentage = totalTasks > 0
              ? (completedTasks / totalTasks * 100).round()
              : 0;

          return Column(
            children: [
              // Progress Summary Card
              Card(
                margin: const EdgeInsets.all(AppConstants.spacingMd),
                color: AppColors.primary.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Today\'s Progress',
                            style: AppTextStyles.titleLarge,
                          ),
                          Text(
                            '$completedTasks/$totalTasks',
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: AppColors.grey200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Text(
                        '$percentage% Complete',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Routine Sections
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMd,
                  ),
                  children: [
                    _buildRoutineSection(
                      '☀️ Morning Routine',
                      Icons.wb_sunny,
                      Colors.orange,
                      morningTasks,
                    ),
                    _buildRoutineSection(
                      '🌤️ Afternoon Routine',
                      Icons.brightness_5,
                      Colors.blue,
                      afternoonTasks,
                    ),
                    _buildRoutineSection(
                      '🌙 Night Routine',
                      Icons.nightlight_round,
                      Colors.indigo,
                      nightTasks,
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
