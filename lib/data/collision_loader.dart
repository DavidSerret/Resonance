import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/collision.dart';

// Add more CSV files here to load them too.
const List<String> dataFiles = [
  'assets/data/MuRun2010B_0.csv',
];

Future<List<Collision>> loadCollisions() async {
  final collisions = <Collision>[];

  for (final path in dataFiles) {
    final text = await rootBundle.loadString(path);
    final lines = const LineSplitter().convert(text);

    // The first line is the header.
    for (final line in lines.skip(1)) {
      if (line.trim().isEmpty) continue;
      collisions.add(Collision.fromCsvLine(line));
    }
  }

  return collisions;
}
