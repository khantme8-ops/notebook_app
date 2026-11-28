import 'package:flutter/material.dart';

/// A notebook is a colour-coded container that groups notes together.
@immutable
class Notebook {
  const Notebook({
    this.id,
    required this.name,
    this.colorValue = 0xFF6366F1,
    this.iconCodePoint = 0xe0b9, // Icons.book_outlined
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final int colorValue;
  final int iconCodePoint;
  final DateTime createdAt;
  final DateTime updatedAt;

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Notebook copyWith({
    int? id,
    String? name,
    int? colorValue,
    int? iconCodePoint,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Notebook(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'name': name,
        'color_value': colorValue,
        'icon_code_point': iconCodePoint,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory Notebook.fromMap(Map<String, Object?> map) => Notebook(
        id: map['id'] as int?,
        name: map['name'] as String? ?? 'Untitled notebook',
        colorValue: map['color_value'] as int? ?? 0xFF6366F1,
        iconCodePoint: map['icon_code_point'] as int? ?? 0xe0b9,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            map['created_at'] as int? ?? 0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
            map['updated_at'] as int? ?? 0),
      );
}
