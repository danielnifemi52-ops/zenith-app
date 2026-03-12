import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/notes/notes_provider.dart';
import 'package:zenith/features/notes/note_card.dart';
import 'package:zenith/shared/widgets/shimmer_widgets.dart';
import 'package:zenith/shared/widgets/zenith_illustrations.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _selectedTag = 'All';

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _buildTagFilter(context, notesAsync),
        ),
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return _buildEmptyState(context);
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return NoteCard(
                note: note,
                onTap: () => context.push('/notes/edit', extra: note),
                timeAgoFormatter: ref.read(notesProvider.notifier).formatTimeAgo,
              );
            },
          );
        },
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ShimmerCard(height: 40, borderRadius: 20), // For tag filter
            const SizedBox(height: 24),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: 6,
              itemBuilder: (_, __) => const ShimmerCard(),
            ),
          ],
        ),
        error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/notes/edit'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTagFilter(BuildContext context, AsyncValue<List<Map<String, dynamic>>> notesAsync) {
    final allTagsSet = <String>{'All'};
    
    // We ideally want all tags from all notes, not just filtered ones
    // But for the UI, let's keep it simple and reactive
    notesAsync.whenData((notes) {
       for (var note in notes) {
         final tags = List<String>.from(note['tags'] ?? []);
         allTagsSet.addAll(tags);
       }
    });

    final tags = allTagsSet.toList()..sort();

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: tags.length,
        itemBuilder: (context, index) {
          final tag = tags[index];
          final isSelected = _selectedTag == tag;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(tag, style: const TextStyle(fontSize: 12)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedTag = tag);
                ref.read(notesProvider.notifier).setFilter(tag);
              },
              backgroundColor: ZenithColors.dim,
              selectedColor: ZenithColors.accent.withOpacity(0.2),
              checkmarkColor: ZenithColors.accent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ZenithIllustration(type: IllustrationType.notes),
          SizedBox(height: 24),
          Text(
            'Your thoughts live here.',
            style: TextStyle(color: ZenithColors.textMuted, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Start capturing your ideas!',
            style: TextStyle(color: ZenithColors.textMuted),
          ),
          SizedBox(height: 24),
          Text(
            'Start capturing ↑',
            style: TextStyle(color: ZenithColors.accent, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
