import 'package:flutter/material.dart';
import 'package:zenith/core/theme.dart';

class NoteCard extends StatelessWidget {
  final Map<String, dynamic> note;
  final VoidCallback onTap;
  final String Function(DateTime) timeAgoFormatter;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.timeAgoFormatter,
  });

  Color _getTagColor(String tag) {
    final colors = [
      const Color(0xffa78bfa), // accent
      const Color(0xff67e8f9), // cyan
      const Color(0xff6ee7b7), // green
      const Color(0xfff87171), // red
      const Color(0xfffbbf24), // yellow
    ];
    return colors[tag.hashCode % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final tags = List<String>.from(note['tags'] ?? []);
    final content = note['content'] ?? '';
    final updatedAt = DateTime.parse(note['updated_at'] ?? note['created_at']);
    final topTagColor = tags.isNotEmpty ? _getTagColor(tags.first) : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ZenithColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            top: BorderSide(color: topTagColor, width: 4),
            left: const BorderSide(color: ZenithColors.border),
            right: const BorderSide(color: ZenithColors.border),
            bottom: const BorderSide(color: ZenithColors.border),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ZenithColors.textPrimary,
                height: 1.4,
              ),
            ),
            const Spacer(),
            if (tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: topTagColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tags.first,
                    style: TextStyle(
                      fontSize: 10,
                      color: topTagColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              timeAgoFormatter(updatedAt),
              style: const TextStyle(
                color: ZenithColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
