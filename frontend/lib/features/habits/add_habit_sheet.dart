import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/habits/habits_provider.dart';

class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key});

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> {
  final _nameController = TextEditingController();
  String _selectedEmoji = '🔥';
  String _selectedColor = '#a78bfa'; // Zenith accent

  final List<String> _emojis = [
    '🔥', '💧', '🥗', '📚', '💪', '🧘', '🚶', '🍎', '🍵', '💻',
    '✍️', '🎸', '🌱', '☀️', '🧹', '🛌', '🧪', '🎨', '🧩', '📸'
  ];

  final List<String> _colors = [
    '#a78bfa', // accent
    '#67e8f9', // cyan
    '#6ee7b7', // green
    '#f87171', // red
    '#fbbf24', // yellow
    '#ec4899', // pink
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'New Habit',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Habit name',
                filled: true,
                fillColor: ZenithColors.dim,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Emoji', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((e) => GestureDetector(
                onTap: () => setState(() => _selectedEmoji = e),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _selectedEmoji == e ? ZenithColors.accent.withOpacity(0.2) : ZenithColors.dim,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedEmoji == e ? ZenithColors.accent : Colors.transparent,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(e, style: const TextStyle(fontSize: 20)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: _colors.map((c) {
                final color = Color(int.parse(c.replaceFirst('#', '0xff')));
                final isSelected = _selectedColor == c;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: isSelected ? const Icon(Icons.check, size: 20, color: Colors.white) : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  ref.read(habitsProvider.notifier).addHabit(
                    name: _nameController.text,
                    emoji: _selectedEmoji,
                    color: _selectedColor,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Habit'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
