import 'package:flutter/material.dart';

import '../data/selection_store.dart';
import '../models/dataset.dart';
import 'segmented_selector.dart';

/// Changes the dataset of Histogram and Measurement. It listens to the store
/// itself: the pages create it with const, so they never rebuild it.
class DatasetSelector extends StatelessWidget {
  const DatasetSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: selectionStore,
      builder: (context, _) => SegmentedSelector<Dataset>(
        options: {for (final dataset in Dataset.values) dataset: dataset.label},
        selected: selectionStore.dataset,
        onChanged: selectionStore.selectDataset,
      ),
    );
  }
}
