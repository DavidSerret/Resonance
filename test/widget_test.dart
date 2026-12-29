import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/data/notebook_store.dart';
import 'package:resonance/data/user_store.dart';
import 'package:resonance/main.dart';
import 'package:resonance/models/app_user.dart';
import 'package:resonance/models/collision.dart';
import 'package:resonance/models/mass_histogram.dart';
import 'package:resonance/screens/collision_detail_page.dart';
import 'package:resonance/screens/registration_page.dart';
import 'package:resonance/widgets/app_buttons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Collision> collisions;
  setUpAll(() async => collisions = await loadCollisions());

  void usePhoneSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('loads every collision in the file', () {
    expect(collisions.length, 10000);
    expect(collisions.first.muon1.px, 3.81713);
    expect(collisions.first.isOppositeCharge, isFalse);
  });

  test('calculated mass matches the first 20 masses in the file', () {
    for (final c in collisions.take(20)) {
      expect(c.calculatedMass, closeTo(c.mass, 0.01));
    }
  });

  test('histogram counts only opposite charge collisions', () {
    final histogram = MassHistogram.fromCollisions(collisions);
    final total = histogram.counts.reduce((a, b) => a + b);
    expect(total, collisions.where((c) => c.isOppositeCharge).length);
  });

  testWidgets('register checks the fields before saving', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const MaterialApp(home: RegistrationPage()));
    await tester.tap(find.text('Register'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });

  testWidgets('register, log in and open every tab', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Maya Rivera');
    await tester.enterText(fields.at(1), 'maya@test.com');
    await tester.enterText(fields.at(2), 'MuonTrail27!');
    await tester.enterText(fields.at(3), 'University of Geneva');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'maya@test.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong password');
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(userStore.currentUser, isNull);

    await tester.enterText(find.byType(TextFormField).at(1), 'MuonTrail27!');
    await tester.tap(find.text('Log in'));
    await tester.runAsync(() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(find.text('Hi, Maya'), findsOneWidget);

    await tester.tap(find.text('Explore Collisions'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 10,000 of 10,000'), findsOneWidget);
    await tester.tap(find.text('Opposite'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 6,258 of 10,000'), findsOneWidget);

    await tester.tap(find.text('Histogram'));
    await tester.pumpAndSettle();
    expect(find.text('250 collisions'), findsOneWidget);
    await tester.tap(find.text('+  Add collisions'));
    await tester.pumpAndSettle();
    expect(find.text('500 collisions'), findsOneWidget);

    await tester.tap(find.text('Notebook'));
    await tester.pumpAndSettle();
    expect(find.text('No saved collisions'), findsOneWidget);
  });

  testWidgets('main button moves down while pressed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PrimaryButton(text: 'Go', onPressed: () {}),
      ),
    );
    final before = tester.getTopLeft(find.text('Go')).dy;
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Go')).dy - before, 5);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Go')).dy, before);
  });

  testWidgets('save, edit and delete a collision', (tester) async {
    usePhoneSize(tester);
    userStore.currentUser = const AppUser(
      name: 'Test',
      email: 'crud@test.com',
      university: 'Test',
    );
    final collision = collisions[1]; // 3.10 GeV, opposite charge
    await tester.pumpWidget(
      MaterialApp(home: CollisionDetailPage(collision: collision)),
    );

    final save = find.text('Save to Notebook');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to Notebook').last);
    await tester.pumpAndSettle();
    expect(notebookStore.entries.single.tag, 'J/ψ candidate');

    final entry = notebookStore.entries.single;
    await notebookStore.update(entry.withText(note: 'Nice', tag: 'x'));
    expect(notebookStore.entries.single.note, 'Nice');
    await notebookStore.delete(entry.id);
    expect(notebookStore.entries, isEmpty);
    await tester.pumpAndSettle();
  });
}
