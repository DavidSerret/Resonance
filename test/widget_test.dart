import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/data/collision_loader.dart';
import 'package:resonance/data/database_helper.dart';
import 'package:resonance/data/notebook_store.dart';
import 'package:resonance/data/theme_store.dart';
import 'package:resonance/data/user_store.dart';
import 'package:resonance/main.dart';
import 'package:resonance/models/app_user.dart';
import 'package:resonance/models/collision.dart';
import 'package:resonance/models/mass_histogram.dart';
import 'package:resonance/screens/histogram_page.dart';
import 'package:resonance/screens/login_page.dart';
import 'package:resonance/screens/profile_page.dart';
import 'package:resonance/screens/registration_page.dart';
import 'package:resonance/widgets/app_buttons.dart';
import 'package:resonance/widgets/segmented_selector.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Collision> collisions;
  late Directory folder;

  setUpAll(() async => collisions = await loadCollisions());

  // Every test starts with an empty database in a temporary folder.
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('resonance_test');
    databaseFactory = databaseFactoryFfiNoIsolate;
    await databaseFactory.setDatabasesPath(folder.path);
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
    userStore.logout();
    await folder.delete(recursive: true);
  });

  const maya = AppUser(
    name: 'Maya Rivera',
    email: 'Maya@test.com',
    university: 'University of Geneva',
  );

  void usePhoneSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('loads every collision in the file', () {
    expect(collisions.length, 50000);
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

  test('the password is never saved as plain text', () async {
    await userStore.register(maya, 'MuonTrail27!');
    await userStore.register(
      const AppUser(name: 'Leo', email: 'leo@test.com', university: 'UniKL'),
      'MuonTrail27!',
    );
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('users');
    expect(rows.toString(), isNot(contains('MuonTrail27!')));
    expect(rows[0]['password_hash'], hasLength(64));
    // Same password, different salt, different hash.
    expect(rows[0]['password_hash'], isNot(rows[1]['password_hash']));
  });

  test('register rejects a repeated email', () async {
    expect(await userStore.register(maya, 'MuonTrail27!'), isTrue);
    expect(await userStore.register(maya, 'other password'), isFalse);
  });

  test('login checks the email and the password', () async {
    await userStore.register(maya, 'MuonTrail27!');
    expect(await userStore.login('nobody@test.com', 'MuonTrail27!'), isFalse);
    expect(await userStore.login('maya@test.com', 'wrong'), isFalse);
    expect(userStore.currentUser, isNull);
    expect(await userStore.login(' MAYA@test.com ', 'MuonTrail27!'), isTrue);
    expect(userStore.currentUser!.name, 'Maya Rivera');
  });

  test('notes and profile are still there after reopening', () async {
    await userStore.register(maya, 'MuonTrail27!');
    await userStore.login('maya@test.com', 'MuonTrail27!');
    await userStore.updateProfile(name: 'Maya R', university: 'UniKL');
    await notebookStore.add(collisions[1], note: 'first', tag: 'a');
    await notebookStore.add(collisions[2], note: 'second', tag: 'b');
    final entry = notebookStore.find(collisions[1])!;
    await notebookStore.update(entry.withText(note: 'edited', tag: 'c'));
    await notebookStore.delete(notebookStore.find(collisions[2])!.id);

    // Closing the file is what happens when the app closes.
    userStore.logout();
    await notebookStore.load();
    expect(notebookStore.entries, isEmpty);
    await DatabaseHelper.instance.close();

    await userStore.login('maya@test.com', 'MuonTrail27!');
    await notebookStore.load();
    expect(userStore.currentUser!.university, 'UniKL');
    expect(notebookStore.entries.single.note, 'edited');
    expect(notebookStore.entries.single.mass, collisions[1].mass);
  });

  test('each user only sees and changes their own notes', () async {
    await userStore.register(maya, 'MuonTrail27!');
    await userStore.login('maya@test.com', 'MuonTrail27!');
    await notebookStore.add(collisions[1], note: 'mine', tag: '');
    final entry = notebookStore.entries.single;

    await userStore.register(
      const AppUser(name: 'Leo', email: 'leo@test.com', university: 'UniKL'),
      'password2',
    );
    await userStore.login('leo@test.com', 'password2');
    await notebookStore.load();
    expect(notebookStore.entries, isEmpty);
    await notebookStore.delete(entry.id);

    await userStore.login('maya@test.com', 'MuonTrail27!');
    await notebookStore.load();
    expect(notebookStore.entries.single.note, 'mine');
  });

  test('the theme is still there after reopening', () async {
    await themeStore.load();
    expect(themeStore.mode, ThemeMode.system);
    await themeStore.setMode(ThemeMode.dark);
    await themeStore.setMode(ThemeMode.light);
    await DatabaseHelper.instance.close();
    await themeStore.load();
    expect(themeStore.mode, ThemeMode.light);
  });

  test('updating an old database keeps the accounts', () async {
    // Same file as the first version of the app, without settings.
    final db = await DatabaseHelper.instance.database;
    await userStore.register(maya, 'MuonTrail27!');
    await db.execute('DROP TABLE settings');
    await db.setVersion(1);
    await DatabaseHelper.instance.close();

    await themeStore.load();
    expect(themeStore.mode, ThemeMode.system);
    expect(await userStore.login('maya@test.com', 'MuonTrail27!'), isTrue);
  });

  testWidgets('changing the theme updates the app at once', (tester) async {
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(LoginPage))).brightness;

    await tester.pumpWidget(const MyApp());
    await tester.runAsync(() => themeStore.setMode(ThemeMode.dark));
    await tester.pump(); // one frame
    expect(brightness(), Brightness.dark);
    await tester.runAsync(() => themeStore.setMode(ThemeMode.light));
    await tester.pump();
    expect(brightness(), Brightness.light);
  });

  testWidgets('the selector shows the chosen theme', (tester) async {
    usePhoneSize(tester);
    userStore.currentUser = maya;
    await tester.runAsync(themeStore.load); // System, on a light phone
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.runAsync(() => themeStore.setMode(ThemeMode.light));
    await tester.pump();
    final selector = tester.widget<SegmentedSelector<ThemeMode>>(
      find.byType(SegmentedSelector<ThemeMode>),
    );
    expect(selector.selected, ThemeMode.light);
  });

  testWidgets('each tap doubles the collisions', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistogramPage(collisions: collisions, onProfile: () {}),
        ),
      ),
    );
    expect(find.text('500 / 50,000'), findsOneWidget);
    for (final count in ['1,000', '2,000', '4,000', '8,000', '16,000']) {
      await tester.tap(find.text('+  Add collisions'));
      await tester.pumpAndSettle();
      expect(find.text('$count / 50,000'), findsOneWidget);
    }
    await tester.tap(find.text('+  Add collisions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+  Add collisions'));
    await tester.pumpAndSettle();
    expect(find.text('50,000 / 50,000'), findsOneWidget);
    expect(find.text('All collisions added'), findsOneWidget);
  });
}
