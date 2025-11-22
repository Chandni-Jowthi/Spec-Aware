import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Complete Daily Routine Screen with Firestore integration
///
/// Features:
/// - Tasks organized by Morning/Afternoon/Night sections
/// - Real-time progress tracking
/// - Save Progress snapshots to Firestore
/// - Export PDF reports to Firebase Storage
/// - Offline-friendly with error handling
///
/// Firestore Structure:
/// tasks/{uid}/items/{id} - Individual task items
/// tasks/{uid}/snapshots/{snapshotId} - Progress snapshots with PDF URLs
class DailyRoutineScreen extends StatefulWidget {
  final String userId; // Pass authenticated user's UID

  const DailyRoutineScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<DailyRoutineScreen> createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<TaskItem> _tasks = [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  /// Load tasks from Firestore or seed default tasks if none exist
  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);

    try {
      final snapshot = await _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('items')
          .orderBy('section')
          .get();

      if (snapshot.docs.isEmpty) {
        // Seed default tasks
        await _seedDefaultTasks();
      } else {
        setState(() {
          _tasks = snapshot.docs
              .map((doc) => TaskItem.fromFirestore(doc))
              .toList();
        });
      }
    } catch (e) {
      _showError('Failed to load tasks: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Seed default tasks for new users
  Future<void> _seedDefaultTasks() async {
    final defaultTasks = [
      // Morning tasks
      TaskItem(
        id: 'morning_1',
        title: 'Wake up and get dressed',
        section: 'morning',
        icon: 'wb_sunny',
        done: false,
      ),
      TaskItem(
        id: 'morning_2',
        title: 'Brush teeth',
        section: 'morning',
        icon: 'clean_hands',
        done: false,
      ),
      TaskItem(
        id: 'morning_3',
        title: 'Eat breakfast',
        section: 'morning',
        icon: 'breakfast_dining',
        done: false,
      ),

      // Afternoon tasks
      TaskItem(
        id: 'afternoon_1',
        title: 'Lunch time',
        section: 'afternoon',
        icon: 'lunch_dining',
        done: false,
      ),
      TaskItem(
        id: 'afternoon_2',
        title: 'Play or activity time',
        section: 'afternoon',
        icon: 'toys',
        done: false,
      ),
      TaskItem(
        id: 'afternoon_3',
        title: 'Snack time',
        section: 'afternoon',
        icon: 'cookie',
        done: false,
      ),

      // Night tasks
      TaskItem(
        id: 'night_1',
        title: 'Dinner time',
        section: 'night',
        icon: 'dinner_dining',
        done: false,
      ),
      TaskItem(
        id: 'night_2',
        title: 'Bath time',
        section: 'night',
        icon: 'bathtub',
        done: false,
      ),
      TaskItem(
        id: 'night_3',
        title: 'Brush teeth before bed',
        section: 'night',
        icon: 'bedtime',
        done: false,
      ),
      TaskItem(
        id: 'night_4',
        title: 'Bedtime story',
        section: 'night',
        icon: 'menu_book',
        done: false,
      ),
    ];

    // Batch write for efficiency
    final batch = _firestore.batch();
    for (final task in defaultTasks) {
      final docRef = _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('items')
          .doc(task.id);
      batch.set(docRef, task.toMap());
    }
    await batch.commit();

    setState(() => _tasks = defaultTasks);
  }

  /// Toggle task completion status
  Future<void> _toggleTask(TaskItem task) async {
    // Update local state immediately for responsive UI
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task.copyWith(done: !task.done);
      }
    });

    // Update Firestore in background
    try {
      await _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('items')
          .doc(task.id)
          .update({
            'done': !task.done,
            'timestamp': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      // Revert on error
      setState(() {
        final index = _tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) {
          _tasks[index] = task;
        }
      });
      _showError('Failed to update task: $e');
    }
  }

  /// Mark all tasks in a section as done
  Future<void> _markSectionDone(String section) async {
    final sectionTasks = _tasks.where((t) => t.section == section).toList();

    // Batch update for performance
    final batch = _firestore.batch();
    for (final task in sectionTasks) {
      final docRef = _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('items')
          .doc(task.id);
      batch.update(docRef, {
        'done': true,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    try {
      await batch.commit();
      setState(() {
        for (var i = 0; i < _tasks.length; i++) {
          if (_tasks[i].section == section) {
            _tasks[i] = _tasks[i].copyWith(done: true);
          }
        }
      });
      _showSuccess('All ${section} tasks marked complete!');
    } catch (e) {
      _showError('Failed to update tasks: $e');
    }
  }

  /// Save progress snapshot to Firestore
  Future<void> _saveProgress() async {
    setState(() => _isSaving = true);

    try {
      final doneCount = _tasks.where((t) => t.done).length;
      final total = _tasks.length;
      final percent = total > 0 ? (doneCount / total * 100).round() : 0;

      await _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('snapshots')
          .add({
            'timestamp': FieldValue.serverTimestamp(),
            'total': total,
            'doneCount': doneCount,
            'percent': percent,
            'items': _tasks.map((t) => t.toMap()).toList(),
            'pdfUrl': null,
          });

      _showSuccess('Progress saved successfully!');
    } catch (e) {
      _showError('Failed to save progress: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  /// Export tasks to PDF and upload to Firebase Storage
  Future<void> _exportToPDF() async {
    // Confirm before exporting
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export to PDF'),
        content: const Text(
          'This will generate a PDF report and upload it to cloud storage. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Export'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isExporting = true);

    try {
      // Generate PDF
      final pdf = await _generatePDF();

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${tempDir.path}/daily_routine_$timestamp.pdf');
      await file.writeAsBytes(await pdf.save());

      // Upload to Firebase Storage
      final storageRef = _storage.ref().child(
        'exports/${widget.userId}/$timestamp.pdf',
      );

      final uploadTask = await storageRef.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Save snapshot with PDF URL
      final doneCount = _tasks.where((t) => t.done).length;
      final total = _tasks.length;
      final percent = total > 0 ? (doneCount / total * 100).round() : 0;

      await _firestore
          .collection('tasks')
          .doc(widget.userId)
          .collection('snapshots')
          .add({
            'timestamp': FieldValue.serverTimestamp(),
            'total': total,
            'doneCount': doneCount,
            'percent': percent,
            'items': _tasks.map((t) => t.toMap()).toList(),
            'pdfUrl': downloadUrl,
          });

      // Show success with PDF URL
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Export Complete'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your report has been exported successfully!'),
                const SizedBox(height: 16),
                Text(
                  'PDF URL:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  downloadUrl,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      _showError('Failed to export PDF: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  /// Generate PDF document
  Future<pw.Document> _generatePDF() async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = DateFormat('MMMM d, y - h:mm a').format(now);

    final doneCount = _tasks.where((t) => t.done).length;
    final total = _tasks.length;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Text(
                'DAILY ROUTINE REPORT',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Generated: $dateStr',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 16),

              // Summary
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'SUMMARY',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text('Total Tasks: $total'),
                    pw.Text('Completed: $doneCount'),
                    pw.Text(
                      'Progress: ${total > 0 ? (doneCount / total * 100).round() : 0}%',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),

              // Tasks by section
              ..._buildPDFSections(),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  /// Build PDF sections for each time of day
  List<pw.Widget> _buildPDFSections() {
    final sections = ['morning', 'afternoon', 'night'];
    final widgets = <pw.Widget>[];

    for (final section in sections) {
      final sectionTasks = _tasks.where((t) => t.section == section).toList();
      if (sectionTasks.isEmpty) continue;

      widgets.add(
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              section.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue700,
              ),
            ),
            pw.SizedBox(height: 8),
            ...sectionTasks.map(
              (task) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Row(
                  children: [
                    pw.Text(
                      task.done ? '☑' : '☐',
                      style: const pw.TextStyle(fontSize: 16),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(task.title),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 16),
          ],
        ),
      );
    }

    return widgets;
  }

  /// Calculate progress statistics
  Map<String, int> get _progressStats {
    final doneCount = _tasks.where((t) => t.done).length;
    final total = _tasks.length;
    final percent = total > 0 ? (doneCount / total * 100).round() : 0;
    return {'done': doneCount, 'total': total, 'percent': percent};
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Routines')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final stats = _progressStats;
    final morningTasks = _tasks.where((t) => t.section == 'morning').toList();
    final afternoonTasks = _tasks
        .where((t) => t.section == 'afternoon')
        .toList();
    final nightTasks = _tasks.where((t) => t.section == 'night').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Routines'),
        actions: [
          // Past snapshots button
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => _showPastSnapshots(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade400, Colors.teal.shade600],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Today\'s Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${stats['done']} of ${stats['total']} done',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: stats['total']! > 0
                      ? stats['done']! / stats['total']!
                      : 0,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${stats['percent']}% Complete',
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // Task Sections
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (morningTasks.isNotEmpty)
                  _SectionWidget(
                    title: 'Morning',
                    icon: Icons.wb_sunny,
                    color: Colors.orange,
                    tasks: morningTasks,
                    onToggle: _toggleTask,
                    onMarkAllDone: () => _markSectionDone('morning'),
                  ),
                if (afternoonTasks.isNotEmpty)
                  _SectionWidget(
                    title: 'Afternoon',
                    icon: Icons.wb_sunny_outlined,
                    color: Colors.amber,
                    tasks: afternoonTasks,
                    onToggle: _toggleTask,
                    onMarkAllDone: () => _markSectionDone('afternoon'),
                  ),
                if (nightTasks.isNotEmpty)
                  _SectionWidget(
                    title: 'Night',
                    icon: Icons.nightlight_round,
                    color: Colors.indigo,
                    tasks: nightTasks,
                    onToggle: _toggleTask,
                    onMarkAllDone: () => _markSectionDone('night'),
                  ),
              ],
            ),
          ),

          // Action Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveProgress,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text('Save Progress'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isExporting ? null : _exportToPDF,
                    icon: _isExporting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.picture_as_pdf),
                    label: const Text('Export PDF'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Show past snapshots dialog
  void _showPastSnapshots() {
    showDialog(
      context: context,
      builder: (context) => _PastSnapshotsDialog(userId: widget.userId),
    );
  }
}

/// Section widget for Morning/Afternoon/Night tasks
class _SectionWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<TaskItem> tasks;
  final Function(TaskItem) onToggle;
  final VoidCallback onMarkAllDone;

  const _SectionWidget({
    required this.title,
    required this.icon,
    required this.color,
    required this.tasks,
    required this.onToggle,
    required this.onMarkAllDone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: onMarkAllDone,
              icon: const Icon(Icons.done_all, size: 16),
              label: const Text('Mark All'),
              style: TextButton.styleFrom(foregroundColor: color),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: tasks.map((task) {
              return Column(
                children: [
                  ListTile(
                    leading: Checkbox(
                      value: task.done,
                      onChanged: (_) => onToggle(task),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.done ? Colors.grey : Colors.black87,
                      ),
                    ),
                    trailing: Icon(
                      _getIconData(task.icon),
                      color: color.withOpacity(0.6),
                      size: 20,
                    ),
                    onTap: () => onToggle(task),
                  ),
                  if (task != tasks.last) const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    final iconMap = {
      'wb_sunny': Icons.wb_sunny,
      'clean_hands': Icons.clean_hands,
      'breakfast_dining': Icons.breakfast_dining,
      'lunch_dining': Icons.lunch_dining,
      'toys': Icons.toys,
      'cookie': Icons.cookie,
      'dinner_dining': Icons.dinner_dining,
      'bathtub': Icons.bathtub,
      'bedtime': Icons.bedtime,
      'menu_book': Icons.menu_book,
    };
    return iconMap[iconName] ?? Icons.check_circle_outline;
  }
}

/// Dialog showing past snapshots
class _PastSnapshotsDialog extends StatelessWidget {
  final String userId;

  const _PastSnapshotsDialog({required this.userId});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Past Exports',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('tasks')
                    .doc(userId)
                    .collection('snapshots')
                    .orderBy('timestamp', descending: true)
                    .limit(20)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No exports yet'));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final timestamp = (data['timestamp'] as Timestamp?)
                          ?.toDate();
                      final pdfUrl = data['pdfUrl'] as String?;
                      final percent = data['percent'] ?? 0;

                      return ListTile(
                        leading: Icon(
                          pdfUrl != null ? Icons.picture_as_pdf : Icons.save,
                          color: pdfUrl != null ? Colors.red : Colors.blue,
                        ),
                        title: Text(
                          timestamp != null
                              ? DateFormat(
                                  'MMM d, y - h:mm a',
                                ).format(timestamp)
                              : 'Unknown date',
                        ),
                        subtitle: Text('$percent% complete'),
                        trailing: pdfUrl != null
                            ? const Icon(Icons.download, size: 20)
                            : null,
                        onTap: pdfUrl != null
                            ? () {
                                // Show PDF URL
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('PDF Link'),
                                    content: SelectableText(pdfUrl),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Task item model
class TaskItem {
  final String id;
  final String title;
  final String section; // 'morning', 'afternoon', 'night'
  final String icon;
  final bool done;
  final DateTime? timestamp;

  TaskItem({
    required this.id,
    required this.title,
    required this.section,
    required this.icon,
    required this.done,
    this.timestamp,
  });

  factory TaskItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskItem(
      id: doc.id,
      title: data['title'] ?? '',
      section: data['section'] ?? 'morning',
      icon: data['icon'] ?? 'check_circle_outline',
      done: data['done'] ?? false,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'section': section,
      'icon': icon,
      'done': done,
      'timestamp': timestamp != null
          ? Timestamp.fromDate(timestamp!)
          : FieldValue.serverTimestamp(),
    };
  }

  TaskItem copyWith({
    String? id,
    String? title,
    String? section,
    String? icon,
    bool? done,
    DateTime? timestamp,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      section: section ?? this.section,
      icon: icon ?? this.icon,
      done: done ?? this.done,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
