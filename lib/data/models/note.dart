import 'package:flutter/material.dart';

/// A single note. Content is stored as Markdown.
@immutable
class Note {
  const Note({
    this.id,
    required this.title,
    required this.content,
    this.notebookId,
    this.colorValue = 0xFFFDF6E3,
    this.isPinned = false,
    this.isFavorite = false,
    this.isArchived = false,
    this.isTrashed = false,
    this.tags = const <String>[],
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final int? id;
  final String title;
  final String content;
  final int? notebookId;
  final int colorValue;
  final bool isPinned;
  final bool isFavorite;
  final bool isArchived;
  final bool isTrashed;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Color get color => Color(colorValue);

  /// First non-empty line of the body, used as a preview.
  String get preview {
    final String plain = content
        .replaceAll(RegExp(r'[#>*_`~\-]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return plain;
  }

  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty;

  Note copyWith({
    int? id,
    String? title,
    String? content,
    int? notebookId,
    bool clearNotebook = false,
    int? colorValue,
    bool? isPinned,
    bool? isFavorite,
    bool? isArchived,
    bool? isTrashed,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      notebookId: clearNotebook ? null : (notebookId ?? this.notebookId),
      colorValue: colorValue ?? this.colorValue,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      isTrashed: isTrashed ?? this.isTrashed,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'title': title,
        'content': content,
        'notebook_id': notebookId,
        'color_value': colorValue,
        'is_pinned': isPinned ? 1 : 0,
        'is_favorite': isFavorite ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'is_trashed': isTrashed ? 1 : 0,
        'tags': tags.join(','),
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
        'deleted_at': deletedAt?.millisecondsSinceEpoch,
      };

  factory Note.fromMap(Map<String, Object?> map) {
    final String rawTags = (map['tags'] as String?) ?? '';
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      notebookId: map['notebook_id'] as int?,
      colorValue: map['color_value'] as int? ?? 0xFFFDF6E3,
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      isArchived: (map['is_archived'] as int? ?? 0) == 1,
      isTrashed: (map['is_trashed'] as int? ?? 0) == 1,
      tags: rawTags.isEmpty
          ? const <String>[]
          : rawTags.split(',').where((String t) => t.isNotEmpty).toList(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['created_at'] as int? ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
          map['updated_at'] as int? ?? 0),
      deletedAt: map['deleted_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['deleted_at'] as int),
    );
  }
}
