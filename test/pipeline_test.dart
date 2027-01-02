import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/analysis/mass_source.dart';
import 'package:resonance/analysis/peak_measurements.dart';
import 'package:resonance/analysis/peak_fit.dart';
import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/data/dimuon_loader.dart';
import 'package:resonance/data/selection_store.dart';
import 'package:resonance/models/collision.dart';
import 'package:resonance/models/dataset.dart';
import 'package:resonance/models/dimuon_histograms.dart';
import 'package:resonance/models/event_selection.dart';
import 'package:resonance/models/mass_histogram.dart';
import 'package:resonance/screens/histogram_page.dart';
import 'package:resonance/widgets/app_buttons.dart';
import 'package:resonance/widgets/segmented_selector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Made by pipeline/validate_2010.py from the same CSV files as the app.
  group('Python and Dart give the same histograms for 2010', () {
    late List<Collision> collisions;
    late Map<String, dynamic> json;
    setUpAll(() async {
      collisions = await loadCollisions();
      json = jsonDecode(File('test/data/python_2010.json').readAsStringSync());
    });

    test('number of collisions', () {
      final python = DimuonHistograms.fromJson(json);
      expect(python.eventsRead, collisions.length);
      for (final region in DetectorRegion.values) {
        final selected = EventSelection(region: region).apply(collisions);
        expect(
          python.selected[region],
          oppositeChargeMasses(selected).length,
          reason: region.label,
        );
      }
    });

    test('Histogram screen', () {
      final counts = json['screen']['counts'] as Map<String, dynamic>;
      for (final region in DetectorRegion.values) {
        final selected = EventSelection(region: region).apply(collisions);
        expect(
          counts[region.name],
          MassHistogram.fromCollisions(selected).counts,
          reason: region.label,
        );
      }
    });

    test('fine bins around each peak', () {
      final python = DimuonHistograms.fromJson(json);
      for (final region in DetectorRegion.values) {
        final selected = EventSelection(region: region).apply(collisions);
        final masses = oppositeChargeMasses(selected);
        for (final fine in python.peaks[region]!.histograms) {
          final model = jpsiModel.copyWith(
            low: fine.low,
            high: fine.high,
            binWidth: fine.binWidth,
          );
          expect(
            fine.counts,
            model.fillBins(masses),
            reason: '${region.label}, ${fine.low} GeV',
          );
        }
      }
    });
  });

  test('joining bins keeps the total', () {
    final fine = FineHistogram(
      low: 2.4,
      high: 3.6,
      counts: [for (var i = 0; i < 240; i++) i],
    );
    final total = fine.counts.reduce((a, b) => a + b);
    for (final width in [0.01, 0.02, 0.04]) {
      final model = jpsiModel.copyWith(low: 2.4, binWidth: width);
      final counts = fine.rebin(model);
      expect(counts, hasLength(model.binCount));
      expect(counts.reduce((a, b) => a + b), total);
    }
    // 2.6 to 3.6 starts at the small bin 40, and joins them in groups of 4.
    expect(fine.rebin(jpsiModel).first, 40 + 41 + 42 + 43);
    // A small bin cannot be split.
    expect(
      () => fine.rebin(jpsiModel.copyWith(binWidth: 0.008)),
      throwsArgumentError,
    );
  });

  test('the app reads the histograms of 2012', () async {
    final histograms = await loadDimuonHistograms();
    expect(histograms.eventsRead, 61540413);
    const parts = [
      DetectorRegion.barrel,
      DetectorRegion.overlap,
      DetectorRegion.endcap,
    ];
    int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);
    final all = histograms.selected[DetectorRegion.all]!;
    expect(sum(parts.map((r) => histograms.selected[r]!)), all);

    final spectrum = histograms.spectrum[DetectorRegion.all]!;
    expect(spectrum.counts, hasLength(1000));
    expect(sum(spectrum.counts), lessThanOrEqualTo(all));

    // The regions add up to the total in every window and bin of the fits.
    final peaks = histograms.peaks;
    for (final model in [jpsiModel, upsilonModel, zModel]) {
      for (final (low, high) in [
        (model.low, model.high),
        ...model.otherWindows,
      ]) {
        for (final width in [0.5, 1, 2]) {
          final variation = model.copyWith(
            low: low,
            high: high,
            binWidth: model.binWidth * width,
          );
          final total = peaks[DetectorRegion.all]!.countsFor(variation);
          expect(total, hasLength(variation.binCount));
          expect(
            sum(parts.map((r) => sum(peaks[r]!.countsFor(variation)))),
            sum(total),
          );
        }
      }
    }
  });

  test('the J/psi fit of 2012 converges', () async {
    final histograms = await loadDimuonHistograms();
    final counts = histograms.peaks[DetectorRegion.all]!.countsFor(jpsiModel);
    final fit = fitPeak(jpsiModel, counts);
    expect(fit.converged, isTrue);
    expect(fit.isReliable, isTrue);
    expect(fit.mass.value, closeTo(jpsiModel.pdgMass, 0.002 * 3.0969));
    expect(fit.isTooSimple, isTrue);
  });

  test('the upsilon fit of 2012 finds its own alpha', () async {
    final histograms = await loadDimuonHistograms();
    final counts = histograms.peaks[DetectorRegion.all]!.countsFor(
      upsilonModel,
    );
    final fit = fitPeak(upsilonModel, counts);
    expect(fit.converged, isTrue);
    expect(fit.model.hasFreeAlpha, isTrue);
    expect(fit.alpha!.error, inExclusiveRange(0, 0.05));
  });

  testWidgets('2012 shows its spectrum and only cuts by region', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() {
      selectionStore.select(const EventSelection());
      selectionStore.selectDataset(Dataset.run2010);
    });
    final collisions = (await tester.runAsync(loadCollisions))!;
    await tester.runAsync(loadDimuonHistograms);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistogramPage(collisions: collisions, onProfile: () {}),
        ),
      ),
    );
    await tester.tap(find.text('2012 · 61 million collisions'));
    await tester.pumpAndSettle();
    expect(find.text('LOG-LOG SCALE'), findsOneWidget);
    expect(find.text('+  Add collisions'), findsNothing);

    await tester.tap(find.text('Selection'));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    await tester.tap(find.text('Both global'), warnIfMissed: false);
    await tester.tap(find.text('Barrel'));
    await tester.pump();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Apply'));
    await tester.pumpAndSettle();
    expect(selectionStore.selection.region, DetectorRegion.barrel);
    expect(selectionStore.selection.bothGlobal, isFalse);

    await tester.tap(find.text('Measure the peaks'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 200; i++) {
      if (find.text('J/ψ').evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(find.text('J/ψ events'), findsOneWidget);
    // The warning replaces the difference in sigmas.
    expect(find.textContaining('This model is too simple'), findsWidgets);
    expect(find.textContaining(' σ'), findsNothing);
    expect(
      find.text('7,880,218 of 61,540,413 collisions pass'),
      findsOneWidget,
    );

    // The selector of this page also moves to the chosen dataset.
    final selector = find.byType(SegmentedSelector<Dataset>).last;
    await tester.tap(find.text('2010 · 50,000 collisions').last);
    await tester.pump();
    expect(
      tester.widget<SegmentedSelector<Dataset>>(selector).selected,
      Dataset.run2010,
    );
  });

  test('the quality warning appears in 2012 but not in 2010', () async {
    final collisions = await loadCollisions();
    final histograms = await loadDimuonHistograms();
    for (final region in DetectorRegion.values) {
      final selected = EventSelection(region: region).apply(collisions);
      final old = MassList(oppositeChargeMasses(selected));
      for (final model in [jpsiModel, upsilonModel, zModel]) {
        final reason = '${model.name}, ${region.label}';
        final fit2010 = fitPeak(model, old.countsFor(model));
        expect(fit2010.isTooSimple, isFalse, reason: reason);
        final counts = histograms.peaks[region]!.countsFor(model);
        expect(fitPeak(model, counts).isTooSimple, isTrue, reason: reason);
      }
    }
  });
}
