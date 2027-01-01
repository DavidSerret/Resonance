import 'package:flutter/material.dart';

import '../data/selection_store.dart';
import '../models/dataset.dart';
import 'segmented_selector.dart';

/// Changes the dataset of Histogram and Measurement. The page that uses it
/// listens to the store.
class DatasetSelector extends StatelessWidget {
  const DatasetSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return SegmentedSelector<Dataset>(
      options: {for (final dataset in Dataset.values) dataset: dataset.label},
      selected: selectionStore.dataset,
      onChanged: selectionStore.selectDataset,
    );
  }
}
