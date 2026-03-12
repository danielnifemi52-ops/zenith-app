import 'package:hive_flutter/hive_flutter.dart';
import 'package:zenith/services/api_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FocusService {
  FocusService._();
  static final FocusService instance = FocusService._();

  static const String _sessionBoxName = 'focus_sessions';
  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_sessionBoxName);
  }

  /// Get session count for today.
  int getTodaySessionCount() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _box.get(today, defaultValue: 0);
  }

  /// Increment session count locally and sync with backend.
  Future<void> completeSession({
    required String goal,
    required int durationMinutes,
  }) async {
    // 1. Local update
    final today = DateTime.now().toIso8601String().split('T')[0];
    final currentCount = getTodaySessionCount();
    await _box.put(today, currentCount + 1);

    // 2. Remote sync
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      await ApiService.instance.logFocusSession({
        'user_id': userId,
        'goal': goal,
        'duration_minutes': durationMinutes,
        'completed': true,
        'started_at': DateTime.now().subtract(Duration(minutes: durationMinutes)).toIso8601String(),
        'ended_at': DateTime.now().toIso8601String(),
      });
    }
  }
}
