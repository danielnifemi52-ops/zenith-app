import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/habits/habits_provider.dart';
import 'package:zenith/features/habits/habit_card.dart';
import 'package:zenith/features/habits/add_habit_sheet.dart';
import 'package:zenith/shared/widgets/shimmer_widgets.dart';
import 'package:zenith/shared/widgets/zenith_illustrations.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(habitsProvider.notifier).refresh(),
        child: habitsAsync.when(
          data: (habits) {
            if (habits.isEmpty) {
              return _buildEmptyState(context);
            }
            return ListView.builder(
              itemCount: habits.length,
              padding: const EdgeInsets.only(top: 16, bottom: 84),
              itemBuilder: (context, index) {
                final habit = habits[index];
                final logs = (habit['logs'] as List?) ?? [];
                final todayStr = DateTime.now().toIso8601String().split('T')[0];
                final completedToday = logs.any((l) => l['completed_date'] == todayStr);

                return HabitCard(
                  habit: habit,
                  onToggle: () {
                    ref.read(habitsProvider.notifier).toggleHabit(
                      habit['id'].toString(),
                      completedToday,
                    );
                  },
                  onDelete: () {
                    ref.read(habitsProvider.notifier).deleteHabit(
                      habit['id'].toString(),
                    );
                  },
                );
              },
            );
          },
          loading: () => const ShimmerList(itemHeight: 120),
          error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddHabitSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ZenithIllustration(type: IllustrationType.habits),
          SizedBox(height: 24),
          Text(
            'Build your first streak',
            style: TextStyle(color: ZenithColors.textMuted, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Small actions lead to big changes.',
            style: TextStyle(color: ZenithColors.textMuted),
          ),
          SizedBox(height: 24),
          Icon(Icons.arrow_upward, color: ZenithColors.accent),
        ],
      ),
    );
  }
}
