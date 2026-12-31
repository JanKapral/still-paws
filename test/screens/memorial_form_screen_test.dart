import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/screens/memorial_form_screen.dart';

import '../support/fake_journal_repository.dart';

void main() {
  testWidgets('whitespace-only names are rejected and not saved', (
    tester,
  ) async {
    final repository = FakeJournalRepository();

    await tester.pumpWidget(
      MaterialApp(home: MemorialFormScreen(repository: repository)),
    );
    await tester.enterText(find.byKey(const Key('memorial-name-field')), '   ');
    await tester.tap(find.text('Save memorial'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a name.'), findsOneWidget);
    expect(repository.memorials, isEmpty);
  });

  testWidgets('birth after death is rejected and not saved', (tester) async {
    final repository = FakeJournalRepository();

    await tester.pumpWidget(
      MaterialApp(home: MemorialFormScreen(repository: repository)),
    );
    await tester.enterText(find.byKey(const Key('memorial-name-field')), 'Pip');
    await tester.enterText(
      find.byKey(const Key('memorial-birth-date-field')),
      '2025-01-04',
    );
    await tester.enterText(
      find.byKey(const Key('memorial-death-date-field')),
      '2025-01-03',
    );
    await tester.tap(find.text('Save memorial'));
    await tester.pumpAndSettle();

    expect(
      find.text('Birth date must be on or before the passing date.'),
      findsOneWidget,
    );
    expect(repository.memorials, isEmpty);
  });

  testWidgets('invalid calendar dates are rejected and not saved', (
    tester,
  ) async {
    final repository = FakeJournalRepository();

    await tester.pumpWidget(
      MaterialApp(home: MemorialFormScreen(repository: repository)),
    );
    await tester.enterText(find.byKey(const Key('memorial-name-field')), 'Pip');
    await tester.enterText(
      find.byKey(const Key('memorial-birth-date-field')),
      '2025-02-30',
    );
    await tester.tap(find.text('Save memorial'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid date (YYYY-MM-DD).'), findsOneWidget);
    expect(repository.memorials, isEmpty);
  });

  testWidgets('editing pre-fills the memorial details', (tester) async {
    final repository = FakeJournalRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MemorialFormScreen(
          repository: repository,
          memorial: Memorial(
            id: 1,
            name: 'Pip',
            speciesOrBreed: 'Rabbit',
            birthDate: DateTime(2016, 2, 14),
            deathDate: DateTime(2025, 1, 3),
            remembrance: 'A gentle friend.',
          ),
        ),
      ),
    );

    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('memorial-name-field')))
          .controller
          ?.text,
      'Pip',
    );
    expect(find.text('Edit memorial'), findsOneWidget);
  });
}
