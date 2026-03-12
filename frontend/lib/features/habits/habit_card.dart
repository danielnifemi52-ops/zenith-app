import 'package:flutter/material.dart';
import 'package:zenith/core/theme.dart';

class HabitCard extends StatefulWidget {
  final Map<String, dynamic> habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _parseColor(String? colorStr) {
    if (colorStr == null) return ZenithColors.accent;
    try {
      if (colorStr.startsWith('#')) {
        return Color(int.parse(colorStr.replaceFirst('#', '0xff')));
      }
      return ZenithColors.accent;
    } catch (_) {
      return ZenithColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final color = _parseColor(habit['color']);
    final logs = (habit['logs'] as List?) ?? [];
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final completedToday = logs.any((l) => l['completed_date'] == todayStr);
    final streak = habit['current_streak'] ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: ZenithColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: color, width: 4),
            top: const BorderSide(color: ZenithColors.border),
            right: const BorderSide(color: ZenithColors.border),
            bottom: const BorderSide(color: ZenithColors.border),
          ),
        ),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: GestureDetector(
                onTap: () {
                  _controller.forward().then((_) => _controller.reverse());
                  widget.onToggle();
                },
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: completedToday ? color : ZenithColors.textMuted,
                        width: 2,
                      ),
                      color: completedToday ? color : Colors.transparent,
                    ),
                    child: completedToday
                        ? const Icon(Icons.check, size: 20, color: Colors.white)
                        : null,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Text(habit['emoji'] ?? '✨', style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      habit['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              subtitle: streak > 0
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: streak > 7 ? const Color(0xfffcd34d).withOpacity(0.1) : ZenithColors.dim,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '🔥 $streak',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: streak > 7 ? const Color(0xfffcd34d) : Colors.orangeAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.more_vert, size: 20, color: ZenithColors.textMuted),
                onPressed: () => _showDeleteDialog(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 64, right: 16, bottom: 16),
              child: _build7DayGrid(logs, color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build7DayGrid(List logs, Color color) {
    return Row(
      children: List.generate(7, (index) {
        final date = DateTime.now().subtract(Duration(days: 6 - index));
        final dateStr = date.toIso8601String().split('T')[0];
        final isDone = logs.any((l) => l['completed_date'] == dateStr);

        return Padding(
          padding: const EdgeInsets.only(right: 6.0),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isDone ? color : ZenithColors.dim,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit?'),
        content: const Text('This will remove the habit and all its history.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              widget.onDelete();
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
