import 'package:flutter_test/flutter_test.dart';
import 'package:notebook_app/data/models/note.dart';

void main() {
  group('Note model', () {
    final DateTime now = DateTime(2026, 1, 1, 10, 30);

    test('round-trips through toMap / fromMap', () {
      final Note note = Note(
        id: 7,
        title: 'Groceries',
        content: 'Milk\nEggs',
        notebookId: 2,
        colorValue: 0xFFEFF6FF,
        isPinned: true,
        isFavorite: true,
        tags: const <String>['home', 'list'],
        createdAt: now,
        updatedAt: now,
      );

      final Note restored = Note.fromMap(note.toMap());

      expect(restored.id, 7);
      expect(restored.title, 'Groceries');
      expect(restored.content, 'Milk\nEggs');
      expect(restored.notebookId, 2);
      expect(restored.isPinned, isTrue);
      expect(restored.isFavorite, isTrue);
      expect(restored.tags, <String>['home', 'list']);
      expect(restored.createdAt, now);
    });

    test('preview strips markdown syntax', () {
      final Note note = Note(
        title: 'T',
        content: '# Heading\n\n**bold** text',
        createdAt: now,
        updatedAt: now,
      );
      expect(note.preview.contains('#'), isFalse);
      expect(note.preview.contains('*'), isFalse);
      expect(note.preview.contains('Heading'), isTrue);
    });

    test('copyWith can clear the notebook', () {
      final Note note = Note(
        title: 'A',
        content: '',
        notebookId: 3,
        createdAt: now,
        updatedAt: now,
      );
      expect(note.copyWith(clearNotebook: true).notebookId, isNull);
    });
  });
}
