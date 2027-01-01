import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/dimuon_histograms.dart';

const String dimuonFile = 'assets/data/dimuon_2012.json';

DimuonHistograms? _loaded;

/// Reads the histograms of 2012, only the first time that they are needed.
Future<DimuonHistograms> loadDimuonHistograms() async {
  return _loaded ??= DimuonHistograms.fromJson(
    jsonDecode(await rootBundle.loadString(dimuonFile, cache: false))
        as Map<String, dynamic>,
  );
}
