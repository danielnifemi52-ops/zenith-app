import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';

class BlockingService {
  static const _androidChannel = MethodChannel('zenith/blocking');
  static const _windowsChannel = MethodChannel('zenith/blocking_windows');
  static const _eventChannel = EventChannel('zenith/blocking_events');
  
  static final BlockingService instance = BlockingService._();
  BlockingService._() {
    if (Platform.isWindows) {
      _eventChannel.receiveBroadcastStream().listen((event) {
        _blockedEventController.add(Map<String, dynamic>.from(event));
      });
    }
  }

  final _blockedEventController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get blockedEvents => _blockedEventController.stream;

  MethodChannel get _activeChannel => Platform.isAndroid ? _androidChannel : _windowsChannel;

  Future<bool> hasUsageStatsPermission() async {
    if (Platform.isWindows) return true; // Windows doesn't use usage stats service
    return await _activeChannel.invokeMethod<bool>('hasUsageStatsPermission') ?? false;
  }

  Future<void> requestUsageStatsPermission() async {
    if (Platform.isWindows) return;
    await _activeChannel.invokeMethod('requestUsageStatsPermission');
  }

  Future<bool> hasAccessibilityPermission() async {
    if (Platform.isWindows) return true; // Windows monitor runs as background thread
    return await _activeChannel.invokeMethod<bool>('hasAccessibilityPermission') ?? false;
  }

  Future<void> requestAccessibilityPermission() async {
    if (Platform.isWindows) return;
    await _activeChannel.invokeMethod('requestAccessibilityPermission');
  }

  Future<void> startMonitoring(List<Map<String, dynamic>> rules) async {
    if (Platform.isWindows) {
      await _activeChannel.invokeMethod('startProcessMonitor', rules);
      await _activeChannel.invokeMethod('startUIAutomationMonitor', rules);
    } else {
      await _activeChannel.invokeMethod('startBlockingService', rules);
    }
  }

  Future<void> stopMonitoring() async {
    if (Platform.isWindows) {
      await _activeChannel.invokeMethod('stopProcessMonitor');
      await _activeChannel.invokeMethod('stopUIAutomationMonitor');
    } else {
      await _activeChannel.invokeMethod('stopBlockingService');
    }
  }

  Future<List<Map<String, dynamic>>> getInstalledApps() async {
    final List<dynamic>? apps = await _activeChannel.invokeMethod('getInstalledApps');
    return apps?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
  }

  // To be called by native side when a block is triggered
  void notifyBlock(Map<String, dynamic> event) {
    _blockedEventController.add(event);
  }
}
