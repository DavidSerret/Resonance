import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads every collision in the file', () async {
    final collisions = await loadCollisions();
    expect(collisions.length, 10000);

    final first = collisions.first;
    expect(first.run, 146436);
    expect(first.muon1.px, 3.81713);
    expect(first.muon2.type, 'T');
    expect(first.isOppositeCharge, isFalse);
  });

  test('calculated mass matches the first 20 masses in the file', () async {
    final collisions = await loadCollisions();
    for (final c in collisions.take(20)) {
      expect(c.calculatedMass, closeTo(c.mass, 0.01));
    }
  });

  testWidgets('shows the totals on screen', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MyApp());
      await loadCollisions();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    expect(find.textContaining('Collisions loaded: 10000'), findsOneWidget);
  });
}
