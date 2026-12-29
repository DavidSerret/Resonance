import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

import '../models/collision.dart';

// Add more CSV files here to load them too.
const List<String> dataFiles = [
  'assets/data/MuRun2010B_0.csv',
  'assets/data/MuRun2010B_1.csv',
  'assets/data/MuRun2010B_2.csv',
  'assets/data/MuRun2010B_3.csv',
  'assets/data/MuRun2010B_4.csv',
];

Future<List<Collision>> loadCollisions() async {
  final texts = <String>[];
  for (final path in dataFiles) {
    // Not cached: the text is only needed once.
    texts.add(await rootBundle.loadString(path, cache: false));
  }
  // Parsing 50,000 lines is slow, so it runs in another isolate and the
  // interface does not freeze.
  return compute(_parseFiles, texts);
}

List<Collision> _parseFiles(List<String> texts) {
  final collisions = <Collision>[];
  for (final text in texts) {
    final lines = const LineSplitter().convert(text);

    // The first line is the header.
    for (final line in lines.skip(1)) {
      if (line.trim().isEmpty) continue;
      collisions.add(Collision.fromCsvLine(line));
    }
  }
  return collisions;
}
