import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:still_here/app.dart';

void main() {
  test('bundles the Figma illustrations', () async {
    for (final path in [
      'assets/images/garden_scene.png',
      'assets/images/memorial_scene.png',
      'assets/images/sleeping_pet.png',
    ]) {
      final asset = await rootBundle.load(path);
      expect(asset.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  testWidgets('starts with an empty garden', (WidgetTester tester) async {
    await tester.pumpWidget(const StillHereApp());
    await tester.pumpAndSettle();

    expect(find.text('The garden'), findsOneWidget);
    expect(find.text('Add a memorial'), findsOneWidget);
    expect(find.text('Maple'), findsNothing);
  });
}
