import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/models/memory_entry.dart';
import 'package:still_here/screens/memory_book_screen.dart';

import '../support/fake_journal_repository.dart';

void main() {
  Future<void> useReferenceViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('empty memory book invites an entry', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'));

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.single,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Memory book'), findsOneWidget);
    expect(find.text('Keepsakes for Juniper'), findsOneWidget);
    expect(find.text('No memories yet.'), findsOneWidget);
    expect(find.text('Add a memory'), findsOneWidget);
  });

  testWidgets('adds a dated memory and validates required fields', (
    tester,
  ) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'));

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.single,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add a memory'));
    await tester.tap(find.text('Add a memory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save memory'));
    await tester.pump();
    expect(find.text('Please enter a title.'), findsOneWidget);
    expect(find.text('Please enter a memory.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('memory-title-field')),
      'The sunny windowsill',
    );
    await tester.enterText(
      find.byKey(const Key('memory-date-field')),
      '2026-12-30',
    );
    await tester.enterText(
      find.byKey(const Key('memory-body-field')),
      'You watched every bird in the garden.',
    );
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();

    expect(find.text('The sunny windowsill'), findsOneWidget);
    expect(find.text('December 30, 2026'), findsOneWidget);
    expect(find.text('You watched every bird in the garden.'), findsOneWidget);
    expect(repository.memories.single.memorialId, 7);
  });

  testWidgets('edits and deletes a memory after confirmation', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'))
      ..memories.add(
        MemoryEntry(
          id: 1,
          memorialId: 7,
          title: 'A quiet morning',
          occurredOn: DateTime(2024, 8, 11),
          body: 'We watched the rain.',
        ),
      );

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.single,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('A quiet morning'));
    await tester.tap(find.text('A quiet morning'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('memory-title-field')),
      'A favorite morning',
    );
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();
    expect(find.text('A favorite morning'), findsOneWidget);

    await tester.ensureVisible(find.text('A favorite morning'));
    await tester.tap(find.text('A favorite morning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete memory'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this memory?'), findsOneWidget);
    expect(repository.memories, hasLength(1));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No memories yet.'), findsOneWidget);
    expect(repository.memories, isEmpty);
  });

  testWidgets('one pet memories never appear in another pet book', (
    tester,
  ) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.addAll(const [
        Memorial(id: 7, name: 'Juniper'),
        Memorial(id: 8, name: 'Moss'),
      ])
      ..memories.addAll([
        MemoryEntry(
          id: 1,
          memorialId: 7,
          title: 'Juniper only',
          occurredOn: DateTime(2024, 1, 1),
          body: 'A keepsake for Juniper.',
        ),
        MemoryEntry(
          id: 2,
          memorialId: 8,
          title: 'Moss only',
          occurredOn: DateTime(2024, 1, 2),
          body: 'A keepsake for Moss.',
        ),
      ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.first,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Juniper only'), findsOneWidget);
    expect(find.text('Moss only'), findsNothing);
  });
}
