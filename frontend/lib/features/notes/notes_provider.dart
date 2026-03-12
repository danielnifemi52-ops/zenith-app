import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zenith/services/api_service.dart';

class NotesNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  String? _filterTag;

  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];
    
    final allNotes = await ApiService.instance.getNotes(userId);
    
    if (_filterTag != null && _filterTag != 'All') {
      return allNotes.where((note) {
        final tags = List<String>.from(note['tags'] ?? []);
        return tags.contains(_filterTag);
      }).toList();
    }
    
    return allNotes;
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

    if (id == null) {
      await ApiService.instance.createNote({
        'user_id': userId,
        'content': content,
        'tags': tags,
      });
    } else {
      await ApiService.instance.updateNote(id, {
        'content': content,
        'tags': tags,
      });
    }
    ref.invalidateSelf();
  }

  Future<void> deleteNote(String id) async {
    await ApiService.instance.deleteNote(id);
    ref.invalidateSelf();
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
