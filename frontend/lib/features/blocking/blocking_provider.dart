import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zenith/services/api_service.dart';
import 'package:zenith/features/blocking/blocking_service.dart';
import 'package:window_manager/window_manager.dart';
import 'dart:io';

class BlockingState {
  final List<Map<String, dynamic>> rules;
  final int blocksToday;
  final bool hasUsageStats;
  final bool hasAccessibility;
  final bool isServiceRunning;

  BlockingState({
    required this.rules,
    required this.blocksToday,
    required this.hasUsageStats,
    required this.hasAccessibility,
    required this.isServiceRunning,
  });

  BlockingState copyWith({
    List<Map<String, dynamic>>? rules,
    int? blocksToday,
    bool? hasUsageStats,
    bool? hasAccessibility,
    bool? isServiceRunning,
  }) {
    return BlockingState(
      rules: rules ?? this.rules,
      blocksToday: blocksToday ?? this.blocksToday,
      hasUsageStats: hasUsageStats ?? this.hasUsageStats,
      hasAccessibility: hasAccessibility ?? this.hasAccessibility,
      isServiceRunning: isServiceRunning ?? this.isServiceRunning,
    );
  }
}

class BlockingNotifier extends AsyncNotifier<BlockingState> {
  @override
  Future<BlockingState> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return BlockingState(rules: [], blocksToday: 0, hasUsageStats: false, hasAccessibility: false, isServiceRunning: false);

    final rules = await ApiService.instance.getBlockRules(userId);
    final stats = await ApiService.instance.getBlockLogs(userId); // Defaults to today
    final hasUsage = await BlockingService.instance.hasUsageStatsPermission();
    final hasAccess = await BlockingService.instance.hasAccessibilityPermission();
    
    // Start listening for block events
    BlockingService.instance.blockedEvents.listen((event) {
      _handleBlockTriggered(event);
    });

    return BlockingState(
      rules: rules,
      blocksToday: stats.length,
      hasUsageStats: hasUsage,
      hasAccessibility: hasAccess,
      isServiceRunning: false, // In real app, check if service is alive
    );
  }

  Future<void> syncRulesToNative() async {
    final stateData = state.valueOrNull;
    if (stateData != null && (Platform.isWindows || (stateData.hasUsageStats && stateData.hasAccessibility))) {
      final activeRules = stateData.rules.where((r) => r['is_active'] == true).toList();
      await BlockingService.instance.startMonitoring(activeRules);
      state = AsyncValue.data(stateData.copyWith(isServiceRunning: true));
    }
  }

  Future<void> toggleRule(String ruleId, bool isActive) async {
    final stateData = state.valueOrNull;
    if (stateData == null) return;

    await AsyncValue.guard(() async {
      await ApiService.instance.updateBlockRule(ruleId, {'is_active': isActive});
      ref.invalidateSelf();
    });
    // Re-sync rules to native service after updating
    Future.delayed(const Duration(seconds: 1), syncRulesToNative);
  }

  Future<void> updateRule(String ruleId, Map<String, dynamic> data) async {
    await AsyncValue.guard(() async {
      await ApiService.instance.updateBlockRule(ruleId, data);
      ref.invalidateSelf();
    });
    Future.delayed(const Duration(seconds: 1), syncRulesToNative);
  }

  Future<void> deleteRule(String ruleId) async {
    await AsyncValue.guard(() async {
      await ApiService.instance.deleteBlockRule(ruleId);
      ref.invalidateSelf();
    });
    Future.delayed(const Duration(seconds: 1), syncRulesToNative);
  }

  Future<void> refreshPermissions() async {
    final stateData = state.valueOrNull;
    if (stateData == null) return;
    
    final hasUsage = await BlockingService.instance.hasUsageStatsPermission();
    final hasAccess = await BlockingService.instance.hasAccessibilityPermission();
    
    state = AsyncValue.data(stateData.copyWith(
      hasUsageStats: hasUsage,
      hasAccessibility: hasAccess,
    ));
  }

  Future<void> _handleBlockTriggered(Map<String, dynamic> event) async {
    if (Platform.isWindows) {
      // On Windows, we show a native overlay window using window_manager
      await windowManager.ensureInitialized();
      await windowManager.setFullScreen(true);
      await windowManager.setAlwaysOnTop(true);
      await windowManager.show();
      // The router should already be pointing to /block-overlay via deep-link
      // or we can use a callback to navigate.
    }
  }
}

final blockingProvider = AsyncNotifierProvider<BlockingNotifier, BlockingState>(() {
  return BlockingNotifier();
});
