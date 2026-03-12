import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/tasks/tasks_provider.dart';

class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({super.key});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _titleController = TextEditingController();
  String _priority = 'medium';
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: const BoxDecoration(
        color: ZenithColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'New Task',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'What needs to be done?',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _priorityPill('High', const Color(0xfff87171)),
              const SizedBox(width: 8),
              _priorityPill('Medium', const Color(0xfffbbf24)),
              const SizedBox(width: 8),
              _priorityPill('Low', const Color(0xff4ade80)),
            ],
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined, size: 20),
            title: Text(
              _dueDate == null
                  ? 'Set due date'
                  : 'Due: ${_dueDate!.year}-${_dueDate!.month}-${_dueDate!.day}',
              style: TextStyle(
                color: _dueDate == null ? ZenithColors.textMuted : ZenithColors.accent,
              ),
            ),
            onTap: _selectDate,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                ref.read(tasksProvider.notifier).addTask(
                      title: _titleController.text,
                      priority: _priority,
                      dueDate: _dueDate,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Add Task'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _priorityPill(String label, Color color) {
    final isSelected = _priority.toLowerCase() == label.toLowerCase();
    return GestureDetector(
      onTap: () => setState(() => _priority = label.toLowerCase()),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : ZenithColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : ZenithColors.textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
