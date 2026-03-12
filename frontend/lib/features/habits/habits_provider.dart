import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:zenith/services/api_service.dart';
import 'package:zenith/services/offline_sync_service.dart';
import 'package:zenith/services/persistence/cache_service.dart';

class HabitsNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];

    // 1. Load from cache
    final cached = CacheService.instance.getCachedHabits();
    if (cached.isNotEmpty) {
      _fetchAndCache(userId);
      return cached;
    }

    // 2. Fetch from API
    return _fetchAndCache(userId);
  }

  Future<List<Map<String, dynamic>>> _fetchAndCache(String userId) async {
    try {
      final habits = await ApiService.instance.getHabits(userId);
      await CacheService.instance.cacheHabits(habits);
      state = AsyncValue.data(habits);
      return habits;
    } catch (e) {
      if (state.hasValue) return state.value!;
      rethrow;
    }
  }

  Future<void> addHabit({
    required String name,
    required String emoji,
    required String color,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final newHabit = {
      'user_id': userId,
      'name': name,
      'emoji': emoji,
      'color': color,
      'current_streak': 0,
      'longest_streak': 0,
    };

    final currentHabits = state.valueOrNull ?? [];
    state = AsyncValue.data([...currentHabits, newHabit]);

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        await ApiService.instance.createHabit(newHabit);
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/habits',
          method: 'POST',
          data: newHabit,
        );
      }
    } catch (e) {
      // Sync service handles retry
    }
  }

  Future<void> toggleHabit(String habitId, bool completedToday) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        if (completedToday) {
          await ApiService.instance.deleteHabitLog(habitId);
        } else {
          await ApiService.instance.logHabit({'habit_id': habitId});
        }
        ref.invalidateSelf();
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/habit-logs',
          method: 'POST',
          data: {'habit_id': habitId},
        );
      }
    } catch (e) {
      // Sync service handles retry
    }
  }

  Future<void> deleteHabit(String id) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        await ApiService.instance.deleteHabit(id);
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/habits/$id',
          method: 'DELETE',
        );
      }
      ref.invalidateSelf();
    } catch (e) {
      // Handled
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build());
  }
}

final habitsProvider = AsyncNotifierProvider<HabitsNotifier, List<Map<String, dynamic>>>(() {
  return HabitsNotifier();
});
