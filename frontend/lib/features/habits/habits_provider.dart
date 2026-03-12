import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zenith/services/api_service.dart';

class HabitsNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];
    return ApiService.instance.getHabits(userId);
  }

  Future<void> addHabit({
    required String name,
    required String emoji,
    required String color,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ApiService.instance.createHabit({
        'user_id': userId,
        'name': name,
        'emoji': emoji,
        'color': color,
        'current_streak': 0,
        'longest_streak': 0,
      });
      return build();
    });
  }

  Future<void> toggleHabit(String habitId, bool completedToday) async {
    state = await AsyncValue.guard(() async {
      if (completedToday) {
        // Un-mark
        await ApiService.instance.deleteHabitLog(habitId);
      } else {
        // Mark as done
        await ApiService.instance.logHabit({'habit_id': habitId});
      }
      return build();
    });
  }

  Future<void> deleteHabit(String id) async {
    state = await AsyncValue.guard(() async {
      await ApiService.instance.deleteHabit(id);
      return build();
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build());
  }
}

final habitsProvider = AsyncNotifierProvider<HabitsNotifier, List<Map<String, dynamic>>>(() {
  return HabitsNotifier();
});
