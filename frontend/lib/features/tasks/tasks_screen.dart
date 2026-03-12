import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/tasks/tasks_provider.dart';
import 'package:zenith/features/tasks/task_tile.dart';
import 'package:zenith/features/tasks/add_task_sheet.dart';
import 'package:zenith/shared/widgets/shimmer_widgets.dart';
import 'package:zenith/shared/widgets/zenith_illustrations.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tasks'),
            Text(
              _formatDate(DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ZenithColors.textMuted,
                  ),
            ),
          ],
        ),
        actions: [
          tasksAsync.when(
            data: (tasks) {
              final incompleteCount = tasks.where((t) => !t['completed']).length;
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Center(
                  child: Text(
                    '$incompleteCount remaining',
                    style: const TextStyle(
                      color: ZenithColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(tasksProvider.notifier).refresh(),
        child: tasksAsync.when(
          data: (tasks) {
            if (tasks.isEmpty) {
              return _buildEmptyState();
            }
            return ListView.builder(
              itemCount: tasks.length,
              padding: const EdgeInsets.only(top: 16, bottom: 84),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  onToggle: (val) {
                    ref.read(tasksProvider.notifier).toggleTask(
                          task['id'].toString(),
                          val ?? false,
                        );
                  },
                  onDelete: () {
                    ref.read(tasksProvider.notifier).deleteTask(
                          task['id'].toString(),
                        );
                  },
                );
              },
            );
          },
          loading: () => const ShimmerList(itemHeight: 70),
          error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddTaskSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ZenithIllustration(type: IllustrationType.tasks),
          SizedBox(height: 24),
          Text(
            'Nothing on your plate today.',
            style: TextStyle(color: ZenithColors.textMuted, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Add a task to get started!',
            style: TextStyle(color: ZenithColors.textMuted),
          ),
          SizedBox(height: 24),
          Text(
            'Add a task ↑',
            style: TextStyle(color: ZenithColors.accent, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
