import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  CacheService._();
  static final CacheService instance = CacheService._();

  late Box _tasksBox;
  late Box _habitsBox;
  late Box _notesBox;
  late Box _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _tasksBox = await Hive.openBox('tasks');
    _habitsBox = await Hive.openBox('habits');
    _notesBox = await Hive.openBox('notes');
    _settingsBox = await Hive.openBox('settings');
  }

  // ─── Tasks ────────────────────────────────────────────────────────────────

  Future<void> cacheTasks(List<Map<String, dynamic>> tasks) async {
    await _tasksBox.put('list', tasks);
  }

  List<Map<String, dynamic>> getCachedTasks() {
    final raw = _tasksBox.get('list', defaultValue: []);
    return List<Map<String, dynamic>>.from(raw.map((e) => Map<String, dynamic>.from(e)));
  }

  // ─── Habits ───────────────────────────────────────────────────────────────

  Future<void> cacheHabits(List<Map<String, dynamic>> habits) async {
    await _habitsBox.put('list', habits);
  }

  List<Map<String, dynamic>> getCachedHabits() {
    final raw = _habitsBox.get('list', defaultValue: []);
    return List<Map<String, dynamic>>.from(raw.map((e) => Map<String, dynamic>.from(e)));
  }

  // ─── Notes ────────────────────────────────────────────────────────────────

  Future<void> cacheNotes(List<Map<String, dynamic>> notes) async {
    await _notesBox.put('list', notes);
  }

  List<Map<String, dynamic>> getCachedNotes() {
    final raw = _notesBox.get('list', defaultValue: []);
    return List<Map<String, dynamic>>.from(raw.map((e) => Map<String, dynamic>.from(e)));
  }

  // ─── Settings / Sync ──────────────────────────────────────────────────────

  Future<void> setSyncQueue(List<Map<String, dynamic>> queue) async {
    await _settingsBox.put('sync_queue', queue);
  }

  List<Map<String, dynamic>> getSyncQueue() {
    final raw = _settingsBox.get('sync_queue', defaultValue: []);
    return List<Map<String, dynamic>>.from(raw.map((e) => Map<String, dynamic>.from(e)));
  }
}
