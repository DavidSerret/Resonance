import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';

import '../analysis/peak_fit.dart';
import '../analysis/peak_measurements.dart';
import '../data/dimuon_loader.dart';
import '../data/selection_store.dart';
import '../models/collision.dart';
import '../models/dataset.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/dataset_selector.dart';
import '../widgets/peak_chart.dart';
import '../widgets/resolution_chart.dart';
import '../widgets/selection_card.dart';

part 'measurement_page_state.dart';

class MeasurementPage extends StatefulWidget {
  final List<Collision> collisions;

  const MeasurementPage({super.key, required this.collisions});

  @override
  State<MeasurementPage> createState() => _MeasurementPageState();
}
