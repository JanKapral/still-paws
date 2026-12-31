import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/models/memory_entry.dart';
import 'package:still_here/screens/memory_book_screen.dart';
import 'package:still_here/screens/memory_form_screen.dart';

import '../support/fake_journal_repository.dart';

void main() {
  Future<void> useReferenceViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> scrollFormTo(WidgetTester tester, Finder target) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final listView = find.descendant(
      of: find.byType(MemoryFormScreen),
      matching: find.byType(ListView),
    );
    final scrollable = find
        .descendant(of: listView, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(target, 300, scrollable: scrollable);
    await tester.ensureVisible(target);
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

    expect(find.text("JUNIPER'S KEEPSAKES"), findsOneWidget);
    expect(find.text('Memory book'), findsOneWidget);
    expect(
      find.text('The little things I never want to forget.'),
      findsOneWidget,
    );
    expect(find.text('FAVORITE MOMENTS'), findsOneWidget);
    expect(find.text('00'), findsOneWidget);
    expect(find.text('The small things stay with us.'), findsOneWidget);
    expect(find.text('No memories yet.'), findsOneWidget);
    expect(find.text('Add a memory'), findsOneWidget);
  });

  testWidgets('memory load errors can be retried', (tester) async {
    await useReferenceViewport(tester);
    final repository = _RecoveringMemoryRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'));

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.single,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Unable to load memories.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('No memories yet.'), findsOneWidget);
    expect(repository.memoryLoadAttempts, 2);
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
    await scrollFormTo(tester, find.text('Save memory'));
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
    await scrollFormTo(tester, find.text('Save memory'));
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();

    expect(find.text('The sunny windowsill'), findsOneWidget);
    expect(find.text('FAVORITE MOMENTS'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
    expect(find.text('December 30, 2026'), findsOneWidget);
    expect(find.text('You watched every bird in the garden.'), findsOneWidget);
    expect(find.text('The small things stay with us.'), findsOneWidget);
    expect(repository.memories.single.memorialId, 7);
  });

  testWidgets('prompts preserve writing and keepsake kind is saved', (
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
    await tester.tap(find.text('Add a memory'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('memory-kind-story')), findsOneWidget);
    expect(find.text('Funny habits'), findsOneWidget);
    expect(find.text('Favorite places'), findsOneWidget);
    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('Firsts'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('memory-body-field')),
      'My own words stay just as I wrote them.',
    );
    await tester.tap(find.byKey(const Key('memory-prompt-funny-habit')));
    await tester.pumpAndSettle();
    expect(find.text('What little habit made you smile?'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('memory-body-field')))
          .controller
          ?.text,
      'My own words stay just as I wrote them.',
    );

    await tester.tap(find.byKey(const Key('memory-kind-letter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('memory-prompt-letter')));
    await tester.pumpAndSettle();
    expect(
      find.text('What would you like to tell them today?'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('memory-title-field')),
      'A letter for Juniper',
    );
    await scrollFormTo(tester, find.text('Save memory'));
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();

    expect(repository.memories.single.kind, MemoryKind.letter);
    expect(
      repository.memories.single.body,
      'My own words stay just as I wrote them.',
    );
  });

  testWidgets('memory cards identify each keepsake type', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'))
      ..memories.addAll([
        MemoryEntry(
          id: 1,
          memorialId: 7,
          title: 'A story',
          occurredOn: DateTime(2024, 1, 1),
          body: 'A favorite moment.',
        ),
        MemoryEntry(
          id: 2,
          memorialId: 7,
          title: 'A letter',
          occurredOn: DateTime(2024, 1, 2),
          body: 'Words for Juniper.',
          kind: MemoryKind.letter,
        ),
        MemoryEntry(
          id: 3,
          memorialId: 7,
          title: 'A recipe',
          occurredOn: DateTime(2024, 1, 3),
          body: 'A favorite treat.',
          kind: MemoryKind.recipe,
        ),
      ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MemoryBookScreen(
          repository: repository,
          memorial: repository.memorials.single,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    try {
      for (final kind in ['Story', 'Letter', 'Recipe']) {
        expect(find.text(kind), findsOneWidget);
        expect(find.bySemanticsLabel('Keepsake type: $kind'), findsOneWidget);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('editing a memory preserves its keepsake kind', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'))
      ..memories.add(
        MemoryEntry(
          id: 1,
          memorialId: 7,
          title: 'A letter',
          occurredOn: DateTime(2024, 8, 11),
          body: 'Words for Juniper.',
          kind: MemoryKind.letter,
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
    await tester.ensureVisible(find.text('A letter'));
    await tester.tap(find.text('A letter'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('memory-title-field')),
      'A longer letter',
    );
    await scrollFormTo(tester, find.text('Save memory'));
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();

    expect(repository.memories.single.title, 'A longer letter');
    expect(repository.memories.single.kind, MemoryKind.letter);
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
    await scrollFormTo(tester, find.text('Save memory'));
    await tester.tap(find.text('Save memory'));
    await tester.pumpAndSettle();
    expect(find.text('A favorite morning'), findsOneWidget);

    await tester.ensureVisible(find.text('A favorite morning'));
    await tester.tap(find.text('A favorite morning'));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.text('Delete memory'));
    await tester.tap(find.text('Delete memory'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this memory?'), findsOneWidget);
    expect(repository.memories, hasLength(1));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No memories yet.'), findsOneWidget);
    expect(repository.memories, isEmpty);
  });

  testWidgets('failed deletion shows an error and keeps entry for retry', (
    tester,
  ) async {
    await useReferenceViewport(tester);
    final repository = _RecoveringDeleteRepository()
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

    await tester.tap(find.text('A quiet morning'));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.text('Delete memory'));
    await tester.tap(find.text('Delete memory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump();

    expect(
      find.text('Could not delete your memory. Please try again.'),
      findsOneWidget,
    );
    expect(repository.memories.single.title, 'A quiet morning');
    expect(find.text('Edit memory'), findsOneWidget);

    await scrollFormTo(tester, find.text('Delete memory'));
    await tester.tap(find.text('Delete memory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.memories, isEmpty);
    expect(find.text('No memories yet.'), findsOneWidget);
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
          kind: MemoryKind.letter,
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
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Letter'), findsNothing);
  });
}

class _RecoveringMemoryRepository extends FakeJournalRepository {
  int memoryLoadAttempts = 0;

  @override
  Future<List<MemoryEntry>> listMemories(int memorialId) async {
    memoryLoadAttempts++;
    if (memoryLoadAttempts == 1) {
      throw StateError('temporary memory load failure');
    }
    return super.listMemories(memorialId);
  }
}

class _RecoveringDeleteRepository extends FakeJournalRepository {
  bool _shouldFail = true;

  @override
  Future<void> deleteMemory(int id) async {
    if (_shouldFail) {
      _shouldFail = false;
      throw StateError('temporary memory delete failure');
    }
    await super.deleteMemory(id);
  }
}
