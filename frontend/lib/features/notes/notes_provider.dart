import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:zenith/services/api_service.dart';
import 'package:zenith/services/offline_sync_service.dart';
import 'package:zenith/services/persistence/cache_service.dart';

class NotesNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  String? _filterTag;

  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];

    // 1. Load from cache
    final cached = CacheService.instance.getCachedNotes();
    if (cached.isNotEmpty) {
      _fetchAndCache(userId);
      return _filterNotes(cached);
    }

    // 2. Fetch from API
    return _fetchAndCache(userId);
  }

  Future<List<Map<String, dynamic>>> _fetchAndCache(String userId) async {
    try {
      final notes = await ApiService.instance.getNotes(userId);
      await CacheService.instance.cacheNotes(notes);
      state = AsyncValue.data(_filterNotes(notes));
      return notes;
    } catch (e) {
      if (state.hasValue) return state.value!;
      rethrow;
    }
  }

  List<Map<String, dynamic>> _filterNotes(List<Map<String, dynamic>> notes) {
    if (_filterTag != null && _filterTag != 'All') {
      return notes.where((note) {
        final tags = List<String>.from(note['tags'] ?? []);
        return tags.contains(_filterTag);
      }).toList();
    }
    return notes;
  }

  void setFilter(String? tag) {
    _filterTag = tag;
    ref.invalidateSelf();
  }

  Future<void> saveNote({
    String? id,
    required String content,
    required List<String> tags,
  }) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final noteData = {
      'user_id': userId,
      'content': content,
      'tags': tags,
      'updated_at': DateTime.now().toIso8601String(),
    };

    // Optimistic UI
    final currentNotes = state.valueOrNull ?? [];
    if (id == null) {
      state = AsyncValue.data(_filterNotes([...currentNotes, noteData]));
    } else {
      state = AsyncValue.data(_filterNotes(currentNotes.map((n) => n['id'] == id ? {...n, ...noteData} : n).toList()));
    }

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        if (id == null) {
          await ApiService.instance.createNote(noteData);
        } else {
          await ApiService.instance.updateNote(id, noteData);
        }
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: id == null ? '/notes' : '/notes/$id',
          method: id == null ? 'POST' : 'PATCH',
          data: noteData,
        );
      }
      ref.invalidateSelf();
    } catch (e) {
      // Sync service handles retry
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.any((r) => r != ConnectivityResult.none)) {
        await ApiService.instance.deleteNote(id);
      } else {
        await OfflineSyncService.instance.queueOperation(
          endpoint: '/notes/$id',
          method: 'DELETE',
        );
      }
      ref.invalidateSelf();
    } catch (e) {
      // Handled
    }
  }

  String formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Map<String, dynamic>>>(() {
  return NotesNotifier();
});
