import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:zenith/services/api_service.dart';
import 'package:zenith/services/offline_sync_service.dart';
import 'package:zenith/services/persistence/cache_service.dart';

class TasksNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];

    // 1. Load from cache immediately
    final cached = CacheService.instance.getCachedTasks();
    if (cached.isNotEmpty) {
      // Background refresh
      _fetchAndCache(userId);
      return _sortTasks(cached);
    }

    // 2. Fetch from API if cache empty
    return _fetchAndCache(userId);
  }

  Future<List<Map<String, dynamic>>> _fetchAndCache(String userId) async {
    try {
      final tasks = await ApiService.instance.getTasks(userId);
      await CacheService.instance.cacheTasks(tasks);
      state = AsyncValue.data(_sortTasks(tasks));
      return tasks;
    } catch (e) {
      if (state.hasValue) return state.value!;
      rethrow;
    }
  }

  List<Map<String, dynamic>> _sortTasks(List<Map<String, dynamic>> tasks) {
    final sorted = List<Map<String, dynamic>>.from(tasks);
    sorted.sort((a, b) {
      if (a['completed'] != b['completed']) {
        return a['completed'] ? 1 : -1;
      }
      return (b['created_at'] as String).compareTo(a['created_at'] as String);
    });
    return sorted;
  }

  Future<void> addTask({
    required String title,
    required String priority,
    DateTime? dueDate,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final newTask = {
      'user_id': userId,
      'title': title,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
      'completed': false,
      'created_at': DateTime.now().toIso8601String(),
    };

    // Optimistic UI update
    final currentTasks = state.valueOrNull ?? [];
    state = AsyncValue.data(_sortTasks([...currentTasks, newTask]));

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        await ApiService.instance.createTask(newTask);
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/tasks',
          method: 'POST',
          data: newTask,
        );
      }
    } catch (e) {
      // On error, let the sync service handle it or just keep the optimistic state
    }
  }

  Future<void> toggleTask(String id, bool completed) async {
    final currentTasks = state.valueOrNull ?? [];
    state = AsyncValue.data(currentTasks.map((t) {
      if (t['id'] == id) return {...t, 'completed': completed};
      return t;
    }).toList());

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        await ApiService.instance.updateTask(id, {'completed': completed});
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/tasks/$id',
          method: 'PATCH',
          data: {'completed': completed},
        );
      }
    } catch (e) {
      // Handled by sync service if retried
    }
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
