import 'package:flutter/material.dart';
import 'package:zenith/core/theme.dart';

class TaskTile extends StatelessWidget {
  final Map<String, dynamic> task;
  final Function(bool?) onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xfff87171); // #f87171
      case 'medium':
        return const Color(0xfffbbf24); // #fbbf24
      case 'low':
        return const Color(0xff4ade80); // #4ade80
      default:
        return ZenithColors.border;
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = task['completed'] as bool? ?? false;

    return Dismissible(
      key: Key(task['id'].toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.redAccent.withOpacity(0.1),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline, color: Colors.redAccent),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Task?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Opacity(
        opacity: completed ? 0.5 : 1.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: ZenithColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ZenithColors.border),
            ),
            child: ListTile(
              leading: Checkbox(
                value: completed,
                onChanged: onToggle,
                activeColor: ZenithColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              title: Text(
                task['title'] ?? '',
                style: TextStyle(
                  decoration: completed ? TextDecoration.lineThrough : null,
                  color: completed ? ZenithColors.textMuted : ZenithColors.textPrimary,
                ),
              ),
              trailing: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(task['priority'] ?? 'low'),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
