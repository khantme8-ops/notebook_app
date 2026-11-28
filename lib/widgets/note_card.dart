import 'package:flutter/material.dart';

import '../core/utils/date_formatter.dart';
import '../data/models/note.dart';

/// A single note tile used in the home / search / notebook lists.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.notebookName,
    this.compact = false,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? notebookName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color accent = note.color;
    final Color cardColor = isDark
        ? Color.alphaBlend(accent.withOpacity(0.10), const Color(0xFF181B22))
        : accent;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF262A33)
                  : Colors.black.withOpacity(0.05),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      note.title.trim().isEmpty ? 'Untitled note' : note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  if (note.isPinned)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Icon(Icons.push_pin_rounded,
                          size: 15, color: theme.colorScheme.primary),
                    ),
                  if (note.isFavorite)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(Icons.star_rounded,
                          size: 16, color: Colors.amber.shade700),
                    ),
                ],
              ),
              if (note.preview.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  note.preview,
                  maxLines: compact ? 2 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white70 : const Color(0xFF4A4A4A),
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  if (notebookName != null) ...<Widget>[
                    Icon(Icons.book_outlined,
                        size: 13,
                        color: isDark ? Colors.white54 : Colors.black45),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        notebookName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    DateFormatter.relative(note.updatedAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                  ),
                  const Spacer(),
                  if (note.tags.isNotEmpty)
                    Icon(Icons.sell_outlined,
                        size: 13,
                        color: isDark ? Colors.white38 : Colors.black38),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
