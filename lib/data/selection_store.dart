import 'package:flutter/foundation.dart';

import '../models/dataset.dart';
import '../models/event_selection.dart';

/// Dataset and cuts shared by Histogram and Measurement. They are not saved in
/// the database, so the app always opens with 2010 and without cuts.
class SelectionStore extends ChangeNotifier {
  EventSelection _selection = const EventSelection();
  EventSelection get selection => _selection;

  Dataset _dataset = Dataset.run2010;
  Dataset get dataset => _dataset;

  void select(EventSelection selection) {
    _selection = selection;
    notifyListeners();
  }

  void selectDataset(Dataset dataset) {
    if (dataset == _dataset) return;
    _dataset = dataset;
    notifyListeners();
  }
}

final selectionStore = SelectionStore();
