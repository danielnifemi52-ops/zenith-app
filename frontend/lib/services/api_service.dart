import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zenith/services/snackbar_service.dart';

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
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          await _storage.delete(key: 'supabase_access_token');
          SnackbarService.showError('Session expired. Please sign in again.');
          // You might trigger a redirect to login here if using a global navigation state
        }
        return handler.next(error);
      },
    ));
  }

  static final ApiService instance = ApiService._();

  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  Future<T> _handleError<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      String message;
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          message = 'Connection timed out. Check your internet.';
          break;
        case DioExceptionType.sendTimeout:
          message = 'Request send timeout.';
          break;
        case DioExceptionType.receiveTimeout:
          message = 'Server is taking too long to respond.';
          break;
        case DioExceptionType.badResponse:
          final statusCode = e.response?.statusCode;
          final errorData = e.response?.data;
          if (statusCode == 401) {
            message = 'Unauthorized. Please log in again.';
          } else if (statusCode == 403) {
            message = 'Access forbidden.';
          } else if (statusCode == 404) {
            message = 'Resource not found.';
          } else if (statusCode != null && statusCode >= 500) {
            message = 'Server error. Please try again later.';
          } else {
            message = errorData?['error'] ?? 'Unexpected server error ($statusCode)';
          }
          break;
        case DioExceptionType.cancel:
          message = 'Request was cancelled.';
          break;
        case DioExceptionType.connectionError:
          message = 'No internet connection.';
          break;
        default:
          message = 'Network error occurred.';
      }
      SnackbarService.showError(message);
      rethrow;
    } catch (e) {
      SnackbarService.showError('An unexpected error occurred. Please try again.');
      rethrow;
    }
  }

  // ─── Tasks ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getTasks(String userId) => _handleError(() async {
    final res = await _dio.get('/tasks', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  });

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> data) => _handleError(() async {
    final res = await _dio.post('/tasks', data: data);
    return Map<String, dynamic>.from(res.data);
  });

  Future<void> updateTask(String id, Map<String, dynamic> data) => _handleError(() async {
    await _dio.patch('/tasks/$id', data: data);
  });

  Future<void> deleteTask(String id) => _handleError(() async {
    await _dio.delete('/tasks/$id');
  });

  // ─── Habits ───────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getHabits(String userId) => _handleError(() async {
    final res = await _dio.get('/habits', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  });

  Future<Map<String, dynamic>> createHabit(Map<String, dynamic> data) => _handleError(() async {
    final res = await _dio.post('/habits', data: data);
    return Map<String, dynamic>.from(res.data);
  });

  Future<void> logHabit(Map<String, dynamic> data) => _handleError(() async {
    await _dio.post('/habit-logs', data: data);
  });

  Future<void> deleteHabit(String id) => _handleError(() async {
    await _dio.delete('/habits/$id');
  });

  Future<void> deleteHabitLog(String habitId) => _handleError(() async {
    await _dio.delete('/habit-logs/$habitId');
  });

  // ─── Notes ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getNotes(String userId) => _handleError(() async {
    final res = await _dio.get('/notes', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  });

  Future<Map<String, dynamic>> createNote(Map<String, dynamic> data) => _handleError(() async {
    final res = await _dio.post('/notes', data: data);
    return Map<String, dynamic>.from(res.data);
  });

  Future<void> updateNote(String id, Map<String, dynamic> data) => _handleError(() async {
    await _dio.patch('/notes/$id', data: data);
  });

  Future<void> deleteNote(String id) => _handleError(() async {
    await _dio.delete('/notes/$id');
  });

  // ─── Focus sessions ───────────────────────────────────────────────────────

  Future<void> logFocusSession(Map<String, dynamic> data) => _handleError(() async {
    await _dio.post('/focus-sessions', data: data);
  });

  // ─── Block rules ──────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getBlockRules(String userId) => _handleError(() async {
    final res = await _dio.get('/block-rules', queryParameters: {'user_id': userId});
    return List<Map<String, dynamic>>.from(res.data);
  });

  Future<Map<String, dynamic>> createBlockRule(Map<String, dynamic> data) => _handleError(() async {
    final res = await _dio.post('/block-rules', data: data);
    return Map<String, dynamic>.from(res.data);
  });

  Future<void> updateBlockRule(String id, Map<String, dynamic> data) => _handleError(() async {
    await _dio.patch('/block-rules/$id', data: data);
  });

  Future<void> deleteBlockRule(String id) => _handleError(() async {
    await _dio.delete('/block-rules/$id');
  });

  Future<void> logBlockEvent(Map<String, dynamic> data) => _handleError(() async {
    await _dio.post('/block-logs', data: data);
  });

  Future<List<Map<String, dynamic>>> getBlockLogs(String userId, {String? date}) => _handleError(() async {
    final res = await _dio.get('/block-logs', queryParameters: {
      'user_id': userId,
      if (date != null) 'date': date,
    });
    return List<Map<String, dynamic>>.from(res.data);
  });
}
