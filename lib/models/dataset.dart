/// The two sets of collisions that the app can show.
enum Dataset {
  // One by one, so every cut works.
  run2010('2010 · 50,000 collisions'),
  // Already counted in histograms, one per region of the detector.
  run2012('2012 · 61 million collisions');

  final String label;

  const Dataset(this.label);
}
