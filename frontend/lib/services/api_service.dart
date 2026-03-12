import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  ApiService._() {
    _dio = Dio(BaseOptions(
      baseUrl: const String.fromEnvironment(
        'BACKEND_URL',
        defaultValue: 'http://10.0.2.2:3000', // Android emulator → localhost
      ),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'supabase_access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        // TODO: handle 401 → refresh token or redirect to login
        return handler.next(error);
      },
    ));
  }

  static final ApiService instance = ApiService._();

  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  // ─── Tasks ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getTasks(String userId) async {
    final res = await _dio.get('/tasks', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> data) async {
    final res = await _dio.post('/tasks', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    await _dio.patch('/tasks/$id', data: data);
  }

  Future<void> deleteTask(String id) async {
    await _dio.delete('/tasks/$id');
  }

  // ─── Habits ───────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getHabits(String userId) async {
    final res = await _dio.get('/habits', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<Map<String, dynamic>> createHabit(Map<String, dynamic> data) async {
    final res = await _dio.post('/habits', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<void> logHabit(Map<String, dynamic> data) async {
    await _dio.post('/habit-logs', data: data);
  }

  Future<void> deleteHabit(String id) async {
    await _dio.delete('/habits/$id');
  }

  Future<void> deleteHabitLog(String habitId) async {
    await _dio.delete('/habit-logs/$habitId');
  }

  // ─── Notes ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getNotes(String userId) async {
    final res = await _dio.get('/notes', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<Map<String, dynamic>> createNote(Map<String, dynamic> data) async {
    final res = await _dio.post('/notes', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<void> updateNote(String id, Map<String, dynamic> data) async {
    await _dio.patch('/notes/$id', data: data);
  }

  Future<void> deleteNote(String id) async {
    await _dio.delete('/notes/$id');
  }

  // ─── Focus sessions ───────────────────────────────────────────────────────

  Future<void> logFocusSession(Map<String, dynamic> data) async {
    await _dio.post('/focus-sessions', data: data);
  }

  // ─── Block rules ──────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getBlockRules(String userId) async {
    final res = await _dio.get('/block-rules', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<Map<String, dynamic>> createBlockRule(Map<String, dynamic> data) async {
    final res = await _dio.post('/block-rules', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<void> updateBlockRule(String id, Map<String, dynamic> data) async {
    await _dio.patch('/block-rules/$id', data: data);
  }

  Future<void> deleteBlockRule(String id) async {
    await _dio.delete('/block-rules/$id');
  }

  Future<void> logBlockEvent(Map<String, dynamic> data) async {
    await _dio.post('/block-logs', data: data);
  }

  Future<List<Map<String, dynamic>>> getBlockLogs(String userId, {String? date}) async {
    final res = await _dio.get('/block-logs', queryParameters: {
      'user_id': userId,
      if (date != null) 'date': date,
    });
    return List<Map<String, dynamic>>.from(res.data);
  }
}
