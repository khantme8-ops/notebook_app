import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notebook_app/widgets/empty_state.dart';

void main() {
  testWidgets('EmptyState renders title, message and action',
      (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.note_alt_outlined,
            title: 'No notes yet',
            message: 'Create your first note.',
            actionLabel: 'Create a note',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Create your first note.'), findsOneWidget);

    await tester.tap(find.text('Create a note'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
