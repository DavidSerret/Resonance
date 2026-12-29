import 'dart:math';

import 'package:flutter/material.dart';

import '../models/collision.dart';
import '../models/mass_histogram.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_buttons.dart';
import '../widgets/common.dart';
import '../widgets/histogram_chart.dart';

part 'histogram_page_state.dart';

class HistogramPage extends StatefulWidget {
  final List<Collision> collisions;
  final VoidCallback onProfile;

  const HistogramPage({
    super.key,
    required this.collisions,
    required this.onProfile,
  });

  @override
  State<HistogramPage> createState() => _HistogramPageState();
}
