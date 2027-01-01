import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/analysis/peak_measurements.dart';
import 'package:resonance/analysis/shapes.dart';
import 'package:resonance/analysis/systematics.dart';
import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/data/selection_store.dart';
import 'package:resonance/models/collision.dart';
import 'package:resonance/models/event_selection.dart';
import 'package:resonance/screens/histogram_page.dart';
import 'package:resonance/screens/measurement_page.dart';
import 'package:resonance/widgets/app_buttons.dart';

Muon _muon({double pt = 10, double eta = 0, String type = 'G'}) {
  return Muon(
    type: type,
    energy: 0, // not used by the cuts
    px: 0,
    py: 0,
    pz: 0,
    pt: pt,
    eta: eta,
    phi: 0,
    charge: 1,
  );
}

Collision _pair(Muon a, Muon b) {
  return Collision(run: 1, event: 1, muon1: a, muon2: b, fileMass: 0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Collision> collisions;
  late MeasurementResults results; // without cuts
  setUpAll(() async {
    collisions = await loadCollisions();
    results = measureAll(
      MeasurementInput.from(collisions, const EventSelection()),
    );
  });
  tearDown(() => selectionStore.select(const EventSelection()));

  test('the calculated mass matches every mass in the file', () {
    final differences = [
      for (final c in collisions) (c.mass - c.fileMass).abs() / c.fileMass,
    ]..sort();
    expect(differences[differences.length ~/ 2], lessThan(1e-5));
    expect(differences.last, lessThan(1e-4));
  });

  test('the pt cut needs both muons', () {
    const cut = EventSelection(minPt: 5);
    expect(cut.accepts(_pair(_muon(pt: 5), _muon(pt: 30))), isTrue);
    expect(cut.accepts(_pair(_muon(pt: 4.9), _muon(pt: 30))), isFalse);
    expect(cut.accepts(_pair(_muon(pt: 30), _muon(pt: 4.9))), isFalse);
  });

  test('the region comes from the largest |eta|', () {
    for (final (eta1, eta2, region) in [
      (0.1, -0.89, DetectorRegion.barrel),
      (0.1, -0.9, DetectorRegion.overlap),
      (1.4, 0.0, DetectorRegion.overlap),
      (-1.41, 0.2, DetectorRegion.endcap),
    ]) {
      final pair = _pair(_muon(eta: eta1), _muon(eta: eta2));
      for (final other in DetectorRegion.values) {
        expect(
          EventSelection(region: other).accepts(pair),
          other == region || other == DetectorRegion.all,
          reason: '$eta1, $eta2 in ${other.label}',
        );
      }
    }
  });

  test('both global rejects tracker muons', () {
    final global = _pair(_muon(), _muon());
    final mixed = _pair(_muon(), _muon(type: 'T'));
    expect(const EventSelection().accepts(mixed), isTrue);
    expect(const EventSelection(bothGlobal: true).accepts(mixed), isFalse);
    expect(const EventSelection(bothGlobal: true).accepts(global), isTrue);
  });

  test('the barrel has better resolution than the endcap', () {
    final sigma = {for (final r in results.regions) r.region: r.jpsi.sigma};
    final barrel = sigma[DetectorRegion.barrel]!;
    final endcap = sigma[DetectorRegion.endcap]!;
    expect(barrel.value + barrel.error, lessThan(endcap.value - endcap.error));
  });

  test('every peak has a systematic uncertainty', () {
    for (final peak in results.peaks) {
      final s = peak.systematics!;
      for (final source in [s.window, s.binning, s.background, s.shape]) {
        expect(source, greaterThan(0), reason: peak.fit.model.name);
        expect(s.total, greaterThanOrEqualTo(source));
      }
      expect(peak.massWithTotalError!.error, greaterThan(peak.fit.mass.error));
    }
    expect(quadratureSum([3, 4]), 5);
  });

  test('the Crystal Ball is a Gaussian with a smooth tail on the left', () {
    expect(crystalBall(1, 0, 1, 1.5, 4), gaussian(1, 0, 1));
    expect(crystalBall(-3, 0, 1, 1.5, 4), greaterThan(gaussian(-3, 0, 1)));
    final before = crystalBall(-1.500001, 0, 1, 1.5, 4);
    expect(before, closeTo(crystalBall(-1.499999, 0, 1, 1.5, 4), 1e-5));
  });

  testWidgets('the cuts change the histogram and the measurement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistogramPage(collisions: collisions, onProfile: () {}),
        ),
      ),
    );
    expect(find.text('500 of 500 collisions pass'), findsOneWidget);

    await tester.tap(find.text('Selection'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.tap(find.text('Both global'));
    await tester.pump();
    // Nothing is shared until Apply.
    expect(selectionStore.selection.minPt, 0);
    await tester.tap(find.widgetWithText(PrimaryButton, 'Apply'));
    await tester.pumpAndSettle();
    expect(selectionStore.selection.minPt, 20);
    expect(selectionStore.selection.bothGlobal, isTrue);

    const cut = EventSelection(minPt: 20, bothGlobal: true);
    final few = cut.apply(collisions.take(500)).length;
    expect(find.text('$few of 500 collisions pass'), findsOneWidget);

    await tester.tap(find.text('Measure the peaks'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(MeasurementPage), findsOneWidget);
    final all = cut.apply(collisions).length;
    expect(find.text('$all of 50,000 collisions pass'), findsOneWidget);
    final message = find.text('Not enough collisions for this peak');
    for (var i = 0; i < 100 && message.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    // Only the Z has muons this fast.
    expect(message, findsNWidgets(2));
  });
}
