import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zenith/services/api_service.dart';

class TasksNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];
    
    final tasks = await ApiService.instance.getTasks(userId);
    // Sort: Incomplete first, then by priority (simplified), then by date
    tasks.sort((a, b) {
      if (a['completed'] != b['completed']) {
        return a['completed'] ? 1 : -1;
      }
      return (b['created_at'] as String).compareTo(a['created_at'] as String);
    });
    return tasks;
  }

  Future<void> addTask({
    required String title,
    required String priority,
    DateTime? dueDate,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ApiService.instance.createTask({
        'user_id': userId,
        'title': title,
        'priority': priority,
        'due_date': dueDate?.toIso8601String(),
        'completed': false,
      });
      return build();
    });
  }

  Future<void> toggleTask(String id, bool completed) async {
    // Optimistic update would be better, but keep it simple for now
    state = await AsyncValue.guard(() async {
      await ApiService.instance.updateTask(id, {'completed': completed});
      return build();
    });
  }

  Future<void> deleteTask(String id) async {
    state = await AsyncValue.guard(() async {
      await ApiService.instance.deleteTask(id);
      return build();
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build());
  }
}

final tasksProvider = AsyncNotifierProvider<TasksNotifier, List<Map<String, dynamic>>>(() {
  return TasksNotifier();
});
