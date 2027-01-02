import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/models/collision.dart';
import 'package:resonance/screens/histogram_page.dart';
import 'package:resonance/screens/measurement_page.dart';
import 'package:resonance/utils/format.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Collision> collisions;
  setUpAll(() async => collisions = await loadCollisions());

  // Opens the page from the histogram and waits for the fits.
  Future<void> openPage(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistogramPage(collisions: collisions, onProfile: () {}),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Measure the peaks'));
    await tester.tap(find.text('Measure the peaks'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The isolate runs in real time, outside the clock of the test.
    for (var i = 0; i < 100; i++) {
      if (find.text('J/ψ').evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
  }

  // An overflow would make these tests fail too.
  for (final (name, size) in [
    ('portrait', const Size(390, 844)),
    ('landscape', const Size(844, 390)),
  ]) {
    testWidgets('the page shows the three peaks in $name', (tester) async {
      await openPage(tester, size);
      expect(find.byType(MeasurementPage), findsOneWidget);
      for (final text in [
        '31.6 ± 0.7 MeV', // resolution of the J/psi
        '1.413 ± 0.087', // tail of the J/psi
        'J/ψ events',
        '1.25 (fixed)', // tail of the upsilon
        'Υ(3S) events',
        '1.64 ± 0.34 GeV', // resolution of the Z
        'Z events',
      ]) {
        await tester.scrollUntilVisible(
          find.text(text),
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }
    });
  }

  test('a value and its error use the same decimals', () {
    expect(formatMeasured(3.092671, 0.000678), '3.09267 ± 0.00068');
    expect(formatMeasured(90.972, 0.3002), '90.97 ± 0.30');
    expect(formatMeasured(32.951, 0.028, digits: 1), '32.95 ± 0.03');
    expect(formatNumber(70), '70');
    expect(formatNumber(3.0969), '3.0969');
  });
}
