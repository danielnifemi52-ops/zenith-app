import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/notes/notes_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _contentController;
  final _tagController = TextEditingController();
  late List<String> _tags;
  Timer? _debounce;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.note?['content'] ?? '');
    _tags = List<String>.from(widget.note?['tags'] ?? []);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _onContentChanged(String _) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), _save);
  }

  Future<void> _save() async {
    if (_contentController.text.isEmpty) return;
    
    setState(() => _isSaving = true);
    await ref.read(notesProvider.notifier).saveNote(
      id: widget.note?['id'],
      content: _contentController.text,
      tags: _tags,
    );
    if (mounted) setState(() => _isSaving = false);
  }

  void _addTag(String tag) {
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
      _save();
    }
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Note?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(notesProvider.notifier).deleteNote(widget.note!['id']);
                  if (mounted) Navigator.pop(context);
                }
              },
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _isSaving 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : TextButton(
                    onPressed: () async {
                      await _save();
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text('Save', style: TextStyle(color: ZenithColors.accent, fontWeight: FontWeight.bold)),
                  ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                controller: _contentController,
                autofocus: widget.note == null,
                maxLines: null,
                onChanged: _onContentChanged,
                style: const TextStyle(fontSize: 18, color: ZenithColors.textPrimary, height: 1.6),
                decoration: const InputDecoration(
                  hintText: 'Start typing...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: ZenithColors.textMuted),
                ),
              ),
            ),
          ),
          _buildTagBar(),
        ],
      ),
    );
  }

  Widget _buildTagBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ZenithColors.card,
        border: const Border(top: BorderSide(color: ZenithColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_tags.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _tags.map((tag) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Chip(
                    label: Text(tag, style: const TextStyle(fontSize: 12)),
                    onDeleted: () => _removeTag(tag),
                    backgroundColor: ZenithColors.dim,
                    deleteIconColor: ZenithColors.textMuted,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                )).toList(),
              ),
            ),
          TextField(
            controller: _tagController,
            onSubmitted: _addTag,
            decoration: const InputDecoration(
              hintText: 'Add tag...',
              prefixIcon: Icon(Icons.label_outline, size: 20),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }
}
