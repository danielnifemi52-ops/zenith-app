import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:zenith/services/api_service.dart';
import 'package:zenith/services/persistence/cache_service.dart';
import 'package:zenith/services/snackbar_service.dart';

class OfflineSyncService {
  OfflineSyncService._();
  static final OfflineSyncService instance = OfflineSyncService._();

  final _syncQueue = <Map<String, dynamic>>[];
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;
  final _syncStatusController = StreamController<bool>.broadcast();
  Stream<bool> get syncStatusStream => _syncStatusController.stream;

  static const int maxRetries = 3;

  void init() {
    _syncQueue.addAll(CacheService.instance.getSyncQueue());
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        _flushQueue();
      }
    });
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncStatusController.close();
  }

  Future<void> queueOperation({
    required String endpoint,
    required String method,
    Map<String, dynamic>? data,
  }) async {
    final op = {
      'endpoint': endpoint,
      'method': method,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
      'retries': 0,
    };
    _syncQueue.add(op);
    await CacheService.instance.setSyncQueue(_syncQueue);
    
    // Try immediate sync if online
    final results = await Connectivity().checkConnectivity();
    if (results.any((r) => r != ConnectivityResult.none)) {
      _flushQueue();
    }
  }

  Future<void> _flushQueue() async {
    if (_syncQueue.isEmpty || _isSyncing) return;

    _isSyncing = true;
    _syncStatusController.add(true);

    final tempQueue = List<Map<String, dynamic>>.from(_syncQueue);
    _syncQueue.clear();
    await CacheService.instance.setSyncQueue(_syncQueue);

    final List<Map<String, dynamic>> failedOps = [];

    for (var op in tempQueue) {
      try {
        final endpoint = op['endpoint'] as String;
        final method = op['method'] as String;
        final data = op['data'] as Map<String, dynamic>?;

        if (method == 'POST') {
          if (endpoint == '/habit-logs') {
            await ApiService.instance.logHabit(data!);
          } else if (endpoint == '/focus-sessions') await ApiService.instance.logFocusSession(data!);
          else if (endpoint == '/tasks') await ApiService.instance.createTask(data!);
          else if (endpoint == '/notes') await ApiService.instance.createNote(data!);
          else if (endpoint == '/block-logs') await ApiService.instance.logBlockEvent(data!);
          else if (endpoint == '/habits') await ApiService.instance.createHabit(data!);
        } else if (method == 'PATCH') {
          final id = endpoint.split('/').last;
          if (endpoint.contains('/tasks/')) {
            await ApiService.instance.updateTask(id, data!);
          } else if (endpoint.contains('/notes/')) await ApiService.instance.updateNote(id, data!);
          else if (endpoint.contains('/block-rules/')) await ApiService.instance.updateBlockRule(id, data!);
        } else if (method == 'DELETE') {
          final id = endpoint.split('/').last;
          if (endpoint.contains('/tasks/')) {
            await ApiService.instance.deleteTask(id);
          } else if (endpoint.contains('/habits/')) await ApiService.instance.deleteHabit(id);
          else if (endpoint.contains('/notes/')) await ApiService.instance.deleteNote(id);
        }
      } catch (e) {
        final retries = (op['retries'] as int? ?? 0) + 1;
        if (retries < maxRetries) {
          op['retries'] = retries;
          failedOps.add(op);
        } else {
          // Log or notify user that this operation failed permanently
          debugPrint('Operation failed permanently: ${op['endpoint']}');
        }
      }
    }

    if (failedOps.isNotEmpty) {
      _syncQueue.addAll(failedOps);
      await CacheService.instance.setSyncQueue(_syncQueue);
    }

    _isSyncing = false;
    _syncStatusController.add(false);

    if (_syncQueue.isEmpty && tempQueue.isNotEmpty) {
      SnackbarService.showMessage('All changes synced successfully');
    }
  }
}
