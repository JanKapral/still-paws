import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_here/models/memorial.dart';
import 'package:still_here/screens/flower_confirmation_screen.dart';
import 'package:still_here/screens/memory_book_screen.dart';
import 'package:still_here/widgets/daisy_tribute.dart';

import '../support/fake_journal_repository.dart';

void main() {
  Future<void> useReferenceViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('shows pet-named confirmation and reads same pet memories', (
    tester,
  ) async {
    await useReferenceViewport(tester);
    final repository = FakeJournalRepository()
      ..memorials.add(const Memorial(id: 7, name: 'Juniper'));

    await tester.pumpWidget(
      MaterialApp(
        home: FlowerConfirmationScreen(
          petName: 'Juniper',
          onReadMemories: () {
            Navigator.of(tester.element(find.byType(FlowerConfirmationScreen)))
                .push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => MemoryBookScreen(
                      repository: repository,
                      memorial: repository.memorials.single,
                    ),
                  ),
                );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A flower for Juniper'), findsOneWidget);
    expect(find.text('A small flower for a life so loved.'), findsOneWidget);
    expect(find.byType(DaisyTribute), findsOneWidget);
    expect(find.text('JUNIPER'), findsOneWidget);
    expect(find.text('MAPLE'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/memorial_scene.png',
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text('Return to the garden'),
        matching: find.byType(ElevatedButton),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text('Read memories'),
        matching: find.byType(OutlinedButton),
      ),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.text('Return to the garden')).dy,
      lessThan(tester.getCenter(find.text('Read memories')).dy),
    );
    expect(find.text('Return to the garden'), findsOneWidget);
    expect(find.text('Read memories'), findsOneWidget);

    await tester.ensureVisible(find.text('Read memories'));
    await tester.tap(find.text('Read memories'));
    await tester.pumpAndSettle();
    expect(find.text('Memory book'), findsOneWidget);
    expect(find.text("JUNIPER'S KEEPSAKES"), findsOneWidget);
    expect(
      find.text('The little things I never want to forget.'),
      findsOneWidget,
    );
  });

  testWidgets('return action pops to the root garden route', (tester) async {
    await useReferenceViewport(tester);
    var poppedToGarden = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => FlowerConfirmationScreen(
                    petName: 'Juniper',
                    onReadMemories: () {},
                  ),
                ),
              );
            },
            child: const Text('Open garden memorial'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open garden memorial'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Return to the garden'));
    await tester.tap(find.text('Return to the garden'));
    await tester.pumpAndSettle();

    expect(find.text('Open garden memorial'), findsOneWidget);
    poppedToGarden = true;
    expect(poppedToGarden, isTrue);
  });
}
