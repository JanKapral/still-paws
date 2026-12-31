import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/app.dart';
import 'package:still_here/models/memorial.dart';

import '../support/fake_journal_repository.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<void> useReferenceViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('empty garden invites the user to add a memorial', (
    tester,
  ) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository();

    await tester.pumpWidget(StillHereApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('The garden'), findsOneWidget);
    expect(
      find.text('A quiet place to visit the pets you miss.'),
      findsOneWidget,
    );
    expect(find.text('Add a memorial'), findsOneWidget);
    expect(find.text('Maple'), findsNothing);
  });

  testWidgets('repository load errors can be retried', (tester) async {
    await useReferenceViewport(tester);
    final repository = _RecoveringGardenRepository();

    await tester.pumpWidget(StillHereApp(repository: repository));
    await tester.pump();

    expect(find.text('Unable to load your garden.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Add a memorial'), findsOneWidget);
  });

  testWidgets('adding a memorial shows its card in the garden', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository();

    await tester.pumpWidget(StillHereApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add a memorial'));
    await tester.tap(find.text('Add a memorial'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('memorial-name-field')), 'Pip');
    await tester.enterText(
      find.byKey(const Key('memorial-species-field')),
      'Rabbit',
    );
    await tester.enterText(
      find.byKey(const Key('memorial-birth-date-field')),
      '2016-02-14',
    );
    await tester.enterText(
      find.byKey(const Key('memorial-death-date-field')),
      '2025-01-03',
    );
    await tester.tap(find.text('Save memorial'));
    await tester.pumpAndSettle();

    expect(find.text('Pip'), findsOneWidget);
    expect(find.text('Rabbit  ·  2016 – 2025'), findsOneWidget);
    expect(repository.memorials, hasLength(1));
  });

  testWidgets('editing a memorial updates its garden card', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(
        Memorial(
          id: 1,
          name: 'Pip',
          speciesOrBreed: 'Rabbit',
          birthDate: DateTime(2016, 2, 14),
          deathDate: DateTime(2025, 1, 3),
        ),
      );

    await tester.pumpWidget(StillHereApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit memorial'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('memorial-name-field')),
      'Pippin',
    );
    await tester.tap(find.text('Save memorial'));
    await tester.pumpAndSettle();

    expect(find.text('Pippin'), findsOneWidget);
    expect(repository.memorials.single.name, 'Pippin');
    expect(find.text('Pip'), findsNothing);
  });

  testWidgets('deleting a memorial requires confirmation', (tester) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 1, name: 'Pip'));

    await tester.pumpWidget(StillHereApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete memorial'));
    await tester.pumpAndSettle();

    expect(find.text('Remove Pip?'), findsOneWidget);
    expect(repository.memorials, hasLength(1));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.memorials, isEmpty);
    expect(find.text('Pip'), findsNothing);
    expect(find.text('Add a memorial'), findsOneWidget);
  });
}

class _RecoveringGardenRepository extends FakeJournalRepository {
  bool shouldFail = true;

  @override
  Future<List<Memorial>> listMemorials() async {
    if (shouldFail) throw StateError('temporary repository failure');
    return super.listMemorials();
  }
}
