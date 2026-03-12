import 'dart:io' show Platform;
import 'package:flutter/services.dart';

// ─── Domain models ────────────────────────────────────────────────────────────

class BlockRule {
  const BlockRule({
    required this.id,
    required this.targetType,
    required this.targetIdentifier,
    required this.label,
    required this.isActive,
    this.featureKeyword,
    this.scheduleStart,
    this.scheduleEnd,
    this.daysActive = const [],
  });

  final String id;
  final String targetType;       // 'app' | 'feature'
  final String targetIdentifier; // package name (Android) or exe path (Windows)
  final String label;
  final bool isActive;
  final String? featureKeyword;
  final String? scheduleStart;
  final String? scheduleEnd;
  final List<String> daysActive;
}

class BlockEvent {
  const BlockEvent({required this.ruleId, required this.timestamp});
  final String ruleId;
  final DateTime timestamp;
}

// ─── Service ──────────────────────────────────────────────────────────────────

/// Platform-agnostic blocking service.
/// Routes calls to the correct MethodChannel based on [Platform].
class BlockingService {
  BlockingService._();
  static final BlockingService instance = BlockingService._();

  static const _androidChannel = MethodChannel('zenith/blocking');
  static const _windowsChannel = MethodChannel('zenith/blocking_windows');

  MethodChannel get _channel =>
      Platform.isAndroid ? _androidChannel : _windowsChannel;

  // ─── Permissions (Android only) ───────────────────────────────────────────

  Future<bool> hasUsageStatsPermission() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod('hasUsageStatsPermission') as bool;
  }

  Future<void> requestUsageStatsPermission() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('requestUsageStatsPermission');
  }

  Future<bool> hasAccessibilityPermission() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod('hasAccessibilityPermission') as bool;
  }

  Future<void> requestAccessibilityPermission() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('requestAccessibilityPermission');
  }

  // ─── Core ─────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getInstalledApps() async {
    final result = await _channel.invokeMethod('getInstalledApps');
    return List<Map<String, dynamic>>.from(result as List);
  }

  Future<void> startMonitoring(List<BlockRule> rules) async {
    final payload = rules.map((r) => {
      'id': r.id,
      'targetType': r.targetType,
      'targetIdentifier': r.targetIdentifier,
      'featureKeyword': r.featureKeyword,
      'scheduleStart': r.scheduleStart,
      'scheduleEnd': r.scheduleEnd,
      'daysActive': r.daysActive,
    }).toList();

    await _channel.invokeMethod(
      Platform.isAndroid ? 'startBlockingService' : 'startProcessMonitor',
      payload,
    );
  }

  Future<void> stopMonitoring() async {
    await _channel.invokeMethod(
      Platform.isAndroid ? 'stopBlockingService' : 'stopProcessMonitor',
    );
  }
}
