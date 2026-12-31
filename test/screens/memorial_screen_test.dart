import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/screens/memorial_screen.dart';

import '../support/fake_journal_repository.dart';

void main() {
  testWidgets('shows selected pet details and both memorial actions', (
    tester,
  ) async {
    final repository = FakeJournalRepository()
      ..memorials.add(
        Memorial(
          id: 7,
          name: 'Juniper',
          speciesOrBreed: 'Cat',
          birthDate: DateTime(2012, 4, 3),
          deathDate: DateTime(2024, 8, 11),
          remembrance: 'Loved sunny windowsills.',
        ),
      );

    await tester.pumpWidget(
      MaterialApp(home: MemorialScreen(repository: repository, memorialId: 7)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Juniper'), findsWidgets);
    expect(find.text('Cat'), findsOneWidget);
    expect(find.text('2012 – 2024'), findsOneWidget);
    expect(find.text('Loved sunny windowsills.'), findsOneWidget);
    expect(find.text('Leave a flower'), findsOneWidget);
    expect(find.text('Read memories'), findsOneWidget);
    expect(find.text('MAPLE'), findsNothing);
  });

  testWidgets('shows a graceful unavailable state for a missing memorial', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MemorialScreen(
          repository: FakeJournalRepository(),
          memorialId: 999,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Memorial not found'), findsOneWidget);
  });
}
